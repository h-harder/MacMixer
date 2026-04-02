import Foundation
import Combine

/// View model for the speaker / output control panel.
@MainActor
final class SpeakerViewModel: ObservableObject {
    @Published var volume: Float = 0.75
    @Published var isMuted = false
    @Published var balance: Float = 0.0   // -1 left, +1 right
    @Published var outputLevel: Float = 0
    @Published var eqBands: [EQBand] = EQBand.defaultBands
    @Published var eqEnabled = false
    @Published var selectedPreset: EQPreset?
    @Published var limiterEnabled = false
    @Published var limiterThreshold: Float = -1.0  // dB

    private let engineService = AudioEngineService.shared
    private let processingService = AudioProcessingService.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        engineService.$outputLevel
            .receive(on: DispatchQueue.main)
            .assign(to: &$outputLevel)
    }

    func setVolume(_ value: Float) {
        volume = value
        processingService.setVolume(output: value)
    }

    func toggleMute() {
        isMuted.toggle()
        processingService.setMuted(output: isMuted)
    }

    func setBalance(_ value: Float) {
        balance = value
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

    func toggleLimiter() {
        limiterEnabled.toggle()
    }

    func setLimiterThreshold(_ value: Float) {
        limiterThreshold = value
    }
}
