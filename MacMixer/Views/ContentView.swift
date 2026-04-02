import SwiftUI

/// Root content view with sidebar navigation and tier-adaptive detail panel.
struct ContentView: View {
    @ObservedObject var viewModel: AudioMixerViewModel

    var body: some View {
        NavigationSplitView {
            SidebarView(viewModel: viewModel)
        } detail: {
            detailView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.surfaceSecondary)
        }
        .navigationTitle("MacMixer")
        .toolbar {
            ToolbarItem(placement: .automatic) {
                TierSelectorView(selectedTier: $viewModel.currentTier)
            }
        }
    }

    @ViewBuilder
    private var detailView: some View {
        switch viewModel.selectedSection {
        case .overview:
            overviewForCurrentTier
        case .microphone:
            microphoneForCurrentTier
        case .speakers:
            speakersForCurrentTier
        case .routing:
            AudioRoutingView(viewModel: viewModel)
                .padding(24)
        case .effects:
            EffectsChainView()
                .padding(24)
        case .settings:
            SettingsView(viewModel: viewModel)
        }
    }

    // MARK: - Tier-Adaptive Views

    @ViewBuilder
    private var overviewForCurrentTier: some View {
        switch viewModel.currentTier {
        case .basic:
            BasicDashboardView(viewModel: viewModel)
        case .pro:
            ProDashboardView(viewModel: viewModel)
        case .studio:
            StudioDashboardView(viewModel: viewModel)
        }
    }

    @ViewBuilder
    private var microphoneForCurrentTier: some View {
        MicrophoneDetailView(viewModel: viewModel)
    }

    @ViewBuilder
    private var speakersForCurrentTier: some View {
        SpeakerDetailView(viewModel: viewModel)
    }
}

// MARK: - Microphone Detail

struct MicrophoneDetailView: View {
    @ObservedObject var viewModel: AudioMixerViewModel
    @StateObject private var micVM = MicrophoneViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Microphone")
                            .font(.system(size: 28, weight: .bold))
                        Text("Input device controls")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    TierBadgeView(tier: viewModel.currentTier)
                }

                // Level & Volume
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Input Level", systemImage: "mic")
                            .font(.system(size: 14, weight: .semibold))
                        VUMeterView(level: micVM.inputLevel)
                        SimpleVolumeControl(
                            volume: $micVM.volume,
                            icon: "mic",
                            label: "Input Gain"
                        )
                        Button {
                            micVM.toggleMute()
                        } label: {
                            Label(
                                micVM.isMuted ? "Unmute" : "Mute",
                                systemImage: micVM.isMuted ? "mic.slash.fill" : "mic.fill"
                            )
                        }
                        .buttonStyle(.bordered)
                        .tint(micVM.isMuted ? .red : nil)
                    }
                    .card()

                    // Device selector
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Input Device", systemImage: "cable.connector")
                            .font(.system(size: 14, weight: .semibold))
                        DeviceSelectorView(
                            label: "Microphone",
                            icon: "mic",
                            devices: viewModel.inputDevices,
                            selectedID: $viewModel.selectedInputID,
                            onSelect: { viewModel.selectInputDevice($0) }
                        )
                    }
                    .card()
                }

                // Pro+ features
                if viewModel.currentTier != .basic {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Parametric EQ", systemImage: "waveform")
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                            Toggle("", isOn: $micVM.eqEnabled)
                                .toggleStyle(.switch)
                                .controlSize(.small)
                                .labelsHidden()
                        }
                        ParametricEQView(
                            bands: $micVM.eqBands,
                            isEnabled: micVM.eqEnabled,
                            onPresetSelected: { micVM.selectPreset($0) }
                        )
                    }
                    .card()

                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label("Noise Gate", systemImage: "door.left.hand.closed")
                                    .font(.system(size: 14, weight: .semibold))
                                Spacer()
                                Toggle("", isOn: $micVM.noiseGateEnabled)
                                    .toggleStyle(.switch)
                                    .controlSize(.small)
                                    .labelsHidden()
                            }
                            if micVM.noiseGateEnabled {
                                HStack(spacing: 16) {
                                    KnobControl(value: $micVM.noiseGate.threshold, range: -80...0, label: "Threshold", format: "%.0f", suffix: " dB", size: 40, accentColor: .tierColor(for: viewModel.currentTier))
                                    KnobControl(value: $micVM.noiseGate.attack, range: 0.1...50, label: "Attack", format: "%.1f", suffix: " ms", size: 40, accentColor: .tierColor(for: viewModel.currentTier))
                                    KnobControl(value: $micVM.noiseGate.release, range: 10...1000, label: "Release", format: "%.0f", suffix: " ms", size: 40, accentColor: .tierColor(for: viewModel.currentTier))
                                }
                            }
                        }
                        .card()

                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label("Compressor", systemImage: "rectangle.compress.vertical")
                                    .font(.system(size: 14, weight: .semibold))
                                Spacer()
                                Toggle("", isOn: $micVM.compressorEnabled)
                                    .toggleStyle(.switch)
                                    .controlSize(.small)
                                    .labelsHidden()
                            }
                            if micVM.compressorEnabled {
                                HStack(spacing: 16) {
                                    KnobControl(value: $micVM.compressor.threshold, range: -60...0, label: "Thresh", format: "%.0f", suffix: " dB", size: 40, accentColor: .tierColor(for: viewModel.currentTier))
                                    KnobControl(value: $micVM.compressor.ratio, range: 1...20, label: "Ratio", format: "%.1f", suffix: ":1", size: 40, accentColor: .tierColor(for: viewModel.currentTier))
                                    KnobControl(value: $micVM.compressor.attack, range: 0.1...200, label: "Attack", format: "%.1f", suffix: " ms", size: 40, accentColor: .tierColor(for: viewModel.currentTier))
                                }
                            }
                        }
                        .card()
                    }
                }
            }
            .padding(24)
        }
    }
}

// MARK: - Speaker Detail

struct SpeakerDetailView: View {
    @ObservedObject var viewModel: AudioMixerViewModel
    @StateObject private var speakerVM = SpeakerViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Speakers")
                            .font(.system(size: 28, weight: .bold))
                        Text("Output device controls")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    TierBadgeView(tier: viewModel.currentTier)
                }

                // Level & Volume
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Output Level", systemImage: "hifispeaker.2")
                            .font(.system(size: 14, weight: .semibold))
                        VUMeterView(level: speakerVM.outputLevel)
                        SimpleVolumeControl(
                            volume: $speakerVM.volume,
                            icon: "speaker.wave.2",
                            label: "Output Volume"
                        )

                        // Balance
                        HStack {
                            Text("L")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.secondary)
                            Slider(value: $speakerVM.balance, in: -1...1)
                                .tint(.tierColor(for: viewModel.currentTier))
                            Text("R")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.secondary)
                        }

                        Button {
                            speakerVM.toggleMute()
                        } label: {
                            Label(
                                speakerVM.isMuted ? "Unmute" : "Mute",
                                systemImage: speakerVM.isMuted ? "speaker.slash.fill" : "speaker.wave.3.fill"
                            )
                        }
                        .buttonStyle(.bordered)
                        .tint(speakerVM.isMuted ? .red : nil)
                    }
                    .card()

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Output Device", systemImage: "cable.connector")
                            .font(.system(size: 14, weight: .semibold))
                        DeviceSelectorView(
                            label: "Speakers",
                            icon: "hifispeaker",
                            devices: viewModel.outputDevices,
                            selectedID: $viewModel.selectedOutputID,
                            onSelect: { viewModel.selectOutputDevice($0) }
                        )
                    }
                    .card()
                }

                // Pro+ EQ
                if viewModel.currentTier != .basic {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Output EQ", systemImage: "waveform")
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                            Toggle("", isOn: $speakerVM.eqEnabled)
                                .toggleStyle(.switch)
                                .controlSize(.small)
                                .labelsHidden()
                        }
                        ParametricEQView(
                            bands: $speakerVM.eqBands,
                            isEnabled: speakerVM.eqEnabled,
                            onPresetSelected: { speakerVM.selectPreset($0) }
                        )
                    }
                    .card()

                    // Limiter
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Output Limiter", systemImage: "rectangle.compress.vertical")
                                .font(.system(size: 14, weight: .semibold))
                            Spacer()
                            Toggle("", isOn: $speakerVM.limiterEnabled)
                                .toggleStyle(.switch)
                                .controlSize(.small)
                                .labelsHidden()
                        }
                        if speakerVM.limiterEnabled {
                            HStack(spacing: 20) {
                                KnobControl(
                                    value: $speakerVM.limiterThreshold,
                                    range: -20...0,
                                    label: "Ceiling",
                                    format: "%.1f",
                                    suffix: " dB",
                                    size: 48,
                                    accentColor: .tierColor(for: viewModel.currentTier)
                                )
                                VStack(spacing: 4) {
                                    Text("Gain Reduction")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundStyle(.secondary)
                                    VUMeterView(level: 0.15)
                                }
                            }
                        }
                    }
                    .card()
                }

                // Studio: Spectrum
                if viewModel.currentTier == .studio {
                    SpectrumAnalyzerView(data: viewModel.spectrumData)
                        .frame(height: 200)
                        .card()
                }
            }
            .padding(24)
        }
    }
}
