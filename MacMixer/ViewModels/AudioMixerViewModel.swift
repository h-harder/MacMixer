import Foundation
import Combine
import SwiftUI

/// Central view model for the MacMixer app state.
@MainActor
final class AudioMixerViewModel: ObservableObject {
    // MARK: - Published State

    @Published var currentTier: TierLevel {
        didSet {
            UserDefaults.standard.set(currentTier.rawValue, forKey: "selectedTier")
            processingService.currentTier = currentTier
        }
    }
    @Published var isEngineRunning = false
    @Published var isDriverInstalled = false
    @Published var selectedSection: SidebarSection = .overview

    // Device state
    @Published var inputDevices: [AudioDevice] = []
    @Published var outputDevices: [AudioDevice] = []
    @Published var selectedInputID: AudioDeviceID = 0
    @Published var selectedOutputID: AudioDeviceID = 0

    // Levels
    @Published var inputLevel: Float = 0
    @Published var outputLevel: Float = 0
    @Published var spectrumData: [Float] = Array(repeating: 0, count: 256)

    // Channels
    @Published var channels: [AudioChannel] = []

    // MARK: - Services

    private let deviceService = AudioDeviceService.shared
    private let engineService = AudioEngineService.shared
    private let virtualService = VirtualDeviceService.shared
    private let processingService = AudioProcessingService.shared
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Sidebar

    enum SidebarSection: String, CaseIterable, Identifiable {
        case overview = "Overview"
        case microphone = "Microphone"
        case speakers = "Speakers"
        case routing = "Routing"
        case effects = "Effects"
        case settings = "Settings"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .overview: return "square.grid.2x2"
            case .microphone: return "mic"
            case .speakers: return "hifispeaker.2"
            case .routing: return "arrow.triangle.branch"
            case .effects: return "wand.and.stars"
            case .settings: return "gearshape"
            }
        }

        func isAvailable(in tier: TierLevel) -> Bool {
            switch self {
            case .overview, .microphone, .speakers, .settings:
                return true
            case .routing:
                return tier == .pro || tier == .studio
            case .effects:
                return tier == .studio
            }
        }
    }

    // MARK: - Init

    init() {
        let savedTier = UserDefaults.standard.string(forKey: "selectedTier") ?? TierLevel.basic.rawValue
        self.currentTier = TierLevel(rawValue: savedTier) ?? .basic
        processingService.currentTier = currentTier

        setupBindings()
        setupDefaultChannels()
    }

    private func setupBindings() {
        deviceService.$inputDevices
            .receive(on: DispatchQueue.main)
            .assign(to: &$inputDevices)

        deviceService.$outputDevices
            .receive(on: DispatchQueue.main)
            .assign(to: &$outputDevices)

        deviceService.$defaultInputID
            .receive(on: DispatchQueue.main)
            .assign(to: &$selectedInputID)

        deviceService.$defaultOutputID
            .receive(on: DispatchQueue.main)
            .assign(to: &$selectedOutputID)

        engineService.$isRunning
            .receive(on: DispatchQueue.main)
            .assign(to: &$isEngineRunning)

        engineService.$inputLevel
            .receive(on: DispatchQueue.main)
            .assign(to: &$inputLevel)

        engineService.$outputLevel
            .receive(on: DispatchQueue.main)
            .assign(to: &$outputLevel)

        engineService.$spectrumData
            .receive(on: DispatchQueue.main)
            .assign(to: &$spectrumData)

        virtualService.$isDriverInstalled
            .receive(on: DispatchQueue.main)
            .assign(to: &$isDriverInstalled)
    }

    private func setupDefaultChannels() {
        channels = [
            AudioChannel(name: "System Audio"),
            AudioChannel(name: "Microphone"),
        ]
    }

    // MARK: - Actions

    func toggleEngine() {
        if isEngineRunning {
            engineService.stop()
        } else {
            try? engineService.start()
        }
    }

    func selectInputDevice(_ id: AudioDeviceID) {
        deviceService.setDefaultDevice(id, forInput: true)
    }

    func selectOutputDevice(_ id: AudioDeviceID) {
        deviceService.setDefaultDevice(id, forInput: false)
    }

    func setInputVolume(_ volume: Float) {
        processingService.setVolume(input: volume)
    }

    func setOutputVolume(_ volume: Float) {
        processingService.setVolume(output: volume)
    }

    func toggleInputMute() {
        if let idx = channels.firstIndex(where: { $0.name == "Microphone" }) {
            channels[idx].isMuted.toggle()
            processingService.setMuted(input: channels[idx].isMuted)
        }
    }

    func toggleOutputMute() {
        if let idx = channels.firstIndex(where: { $0.name == "System Audio" }) {
            channels[idx].isMuted.toggle()
            processingService.setMuted(output: channels[idx].isMuted)
        }
    }

    func addChannel(name: String) {
        channels.append(AudioChannel(name: name))
    }

    func removeChannel(_ id: UUID) {
        channels.removeAll { $0.id == id }
    }

    func activateVirtualDevice() {
        virtualService.activateAsDefault()
    }

    func deactivateVirtualDevice() {
        virtualService.deactivate()
    }
}
