import Foundation
import Combine

/// View model for the microphone control panel.
@MainActor
final class MicrophoneViewModel: ObservableObject {
    @Published var volume: Float = 0.75
    @Published var isMuted = false
    @Published var inputLevel: Float = 0
    @Published var selectedPreset: EQPreset?
    @Published var eqBands: [EQBand] = EQBand.defaultBands
    @Published var eqEnabled = false
    @Published var noiseGateEnabled = false
    @Published var noiseGate: NoiseGateSettings = .default
    @Published var compressorEnabled = false
    @Published var compressor: CompressorSettings = .default

    private let engineService = AudioEngineService.shared
    private let processingService = AudioProcessingService.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        engineService.$inputLevel
            .receive(on: DispatchQueue.main)
            .assign(to: &$inputLevel)
    }

    func setVolume(_ value: Float) {
        volume = value
        processingService.setVolume(input: value)
    }

    func toggleMute() {
        isMuted.toggle()
        processingService.setMuted(input: isMuted)
    }

    func toggleEQ() {
        eqEnabled.toggle()
        if eqEnabled {
            processingService.applyEQ(eqBands)
        } else {
            let flatBands = eqBands.map { band in
                EQBand(id: band.id, frequency: band.frequency, gain: 0, q: band.q, type: band.type)
            }
            processingService.applyEQ(flatBands)
        }
    }

    func updateBand(_ band: EQBand) {
        if let idx = eqBands.firstIndex(where: { $0.id == band.id }) {
            eqBands[idx] = band
            if eqEnabled {
                processingService.applyEQ(eqBands)
            }
        }
    }

    func selectPreset(_ preset: EQPreset) {
        selectedPreset = preset
        processingService.applyPreset(preset)

        for (index, presetBand) in preset.bands.enumerated() where index < eqBands.count {
            eqBands[index].gain = presetBand.gain
            eqBands[index].frequency = presetBand.frequency
            eqBands[index].q = presetBand.q
        }
        eqEnabled = true
    }

    func toggleNoiseGate() {
        noiseGateEnabled.toggle()
        processingService.applyNoiseGate(noiseGate, enabled: noiseGateEnabled)
    }

    func toggleCompressor() {
        compressorEnabled.toggle()
        processingService.applyCompressor(compressor, enabled: compressorEnabled)
    }
}
