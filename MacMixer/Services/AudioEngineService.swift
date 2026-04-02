import Foundation
import AVFoundation
import Combine
import Accelerate

/// Manages the AVAudioEngine pipeline for real-time audio processing.
///
/// Handles microphone capture, speaker output, metering, and the insert
/// chain (EQ, dynamics, effects) that varies by tier.
final class AudioEngineService: ObservableObject {
    static let shared = AudioEngineService()

    @Published var isRunning = false
    @Published var inputLevel: Float = 0
    @Published var outputLevel: Float = 0
    @Published var spectrumData: [Float] = Array(repeating: 0, count: 256)

    private let engine = AVAudioEngine()
    private let inputMixer = AVAudioMixerNode()
    private let outputMixer = AVAudioMixerNode()
    private let eqNode = AVAudioUnitEQ(numberOfBands: 5)
    private var meteringTimer: Timer?

    // MARK: - Lifecycle

    func start() throws {
        guard !isRunning else { return }

        configureGraph()

        try engine.start()
        isRunning = true
        startMetering()
    }

    func stop() {
        engine.stop()
        isRunning = false
        stopMetering()
    }

    // MARK: - Audio Graph

    private func configureGraph() {
        let inputNode = engine.inputNode
        let mainMixer = engine.mainMixerNode
        let output = engine.outputNode

        engine.attach(inputMixer)
        engine.attach(outputMixer)
        engine.attach(eqNode)

        let inputFormat = inputNode.outputFormat(forBus: 0)

        // Input chain: mic -> inputMixer -> EQ -> outputMixer -> mainMixer -> output
        engine.connect(inputNode, to: inputMixer, format: inputFormat)
        engine.connect(inputMixer, to: eqNode, format: inputFormat)
        engine.connect(eqNode, to: outputMixer, format: inputFormat)
        engine.connect(outputMixer, to: mainMixer, format: inputFormat)

        // Enable metering on mixers
        inputMixer.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
            self?.processInputBuffer(buffer)
        }
    }

    // MARK: - Volume & Pan

    func setInputVolume(_ volume: Float) {
        inputMixer.volume = volume
    }

    func setOutputVolume(_ volume: Float) {
        outputMixer.volume = volume
    }

    func setInputMuted(_ muted: Bool) {
        inputMixer.volume = muted ? 0 : 1
    }

    func setOutputMuted(_ muted: Bool) {
        outputMixer.volume = muted ? 0 : 1
    }

    // MARK: - EQ

    func updateEQ(bands: [EQBand]) {
        for (index, band) in bands.prefix(5).enumerated() {
            let eqBand = eqNode.bands[index]
            eqBand.frequency = band.frequency
            eqBand.gain = band.gain
            eqBand.bandwidth = band.q
            eqBand.bypass = false

            switch band.type {
            case .lowShelf:
                eqBand.filterType = .lowShelf
            case .highShelf:
                eqBand.filterType = .highShelf
            case .parametric:
                eqBand.filterType = .parametric
            case .lowPass:
                eqBand.filterType = .lowPass
            case .highPass:
                eqBand.filterType = .highPass
            case .notch:
                eqBand.filterType = .bandStop
            }
        }
    }

    func applyPreset(_ preset: EQPreset) {
        let bands = preset.bands.enumerated().map { index, presetBand in
            EQBand(
                id: UUID(),
                frequency: presetBand.frequency,
                gain: presetBand.gain,
                q: presetBand.q,
                type: index == 0 ? .lowShelf : (index == preset.bands.count - 1 ? .highShelf : .parametric)
            )
        }
        updateEQ(bands: bands)
    }

    // MARK: - Metering

    private func startMetering() {
        meteringTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            self?.updateMetering()
        }
    }

    private func stopMetering() {
        meteringTimer?.invalidate()
        meteringTimer = nil
    }

    private func updateMetering() {
        // Levels are updated via the tap callback
    }

    private func processInputBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }
        let channelCount = Int(buffer.format.channelCount)
        let frameLength = Int(buffer.frameLength)

        var rms: Float = 0
        for channel in 0..<channelCount {
            var channelRms: Float = 0
            vDSP_rmsqv(channelData[channel], 1, &channelRms, vDSP_Length(frameLength))
            rms += channelRms
        }
        rms /= Float(channelCount)

        // Compute spectrum via FFT
        let fftData = computeFFT(channelData[0], frameCount: frameLength)

        DispatchQueue.main.async { [weak self] in
            self?.inputLevel = rms
            self?.spectrumData = fftData
        }
    }

    private func computeFFT(_ data: UnsafePointer<Float>, frameCount: Int) -> [Float] {
        let log2n = vDSP_Length(log2(Float(frameCount)))
        guard let fftSetup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2)) else {
            return Array(repeating: 0, count: 256)
        }
        defer { vDSP_destroy_fftsetup(fftSetup) }

        let halfN = frameCount / 2
        var realPart = [Float](repeating: 0, count: halfN)
        var imagPart = [Float](repeating: 0, count: halfN)

        // Apply Hanning window
        var windowedData = [Float](repeating: 0, count: frameCount)
        var window = [Float](repeating: 0, count: frameCount)
        vDSP_hann_window(&window, vDSP_Length(frameCount), Int32(vDSP_HANN_NORM))
        vDSP_vmul(data, 1, window, 1, &windowedData, 1, vDSP_Length(frameCount))

        windowedData.withUnsafeMutableBufferPointer { bufferPointer in
            bufferPointer.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: halfN) { complexPtr in
                var splitComplex = DSPSplitComplex(realp: &realPart, imagp: &imagPart)
                vDSP_ctoz(complexPtr, 2, &splitComplex, 1, vDSP_Length(halfN))
                vDSP_fft_zrip(fftSetup, &splitComplex, 1, log2n, FFTDirection(FFT_FORWARD))
            }
        }

        var magnitudes = [Float](repeating: 0, count: halfN)
        var splitComplex = DSPSplitComplex(realp: &realPart, imagp: &imagPart)
        vDSP_zvmags(&splitComplex, 1, &magnitudes, 1, vDSP_Length(halfN))

        // Convert to dB and normalize
        var dbMagnitudes = [Float](repeating: 0, count: halfN)
        var one: Float = 1
        vDSP_vdbcon(magnitudes, 1, &one, &dbMagnitudes, 1, vDSP_Length(halfN), 0)

        // Downsample to 256 bins
        let binSize = max(1, halfN / 256)
        var result = [Float](repeating: 0, count: 256)
        for i in 0..<256 {
            let start = i * binSize
            let end = min(start + binSize, halfN)
            if start < halfN {
                let slice = Array(dbMagnitudes[start..<end])
                result[i] = slice.reduce(0, +) / Float(slice.count)
                result[i] = max(0, min(1, (result[i] + 80) / 80)) // Normalize -80dB..0dB -> 0..1
            }
        }

        return result
    }
}
