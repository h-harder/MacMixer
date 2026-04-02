import SwiftUI

/// The Studio tier dashboard - full mixer board with spectrum analysis and effects chains.
struct StudioDashboardView: View {
    @ObservedObject var viewModel: AudioMixerViewModel
    @StateObject private var micVM = MicrophoneViewModel()
    @StateObject private var speakerVM = SpeakerViewModel()

    @State private var selectedTab: StudioTab = .mixer

    enum StudioTab: String, CaseIterable, Identifiable {
        case mixer = "Mixer"
        case spectrum = "Spectrum"
        case effects = "Effects"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .mixer: return "slider.vertical.3"
            case .spectrum: return "waveform.path.ecg.rectangle"
            case .effects: return "wand.and.stars"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerSection
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 12)

            // Tab bar
            tabBar
                .padding(.horizontal, 24)
                .padding(.bottom, 16)

            // Content
            ScrollView {
                switch selectedTab {
                case .mixer:
                    mixerContent
                case .spectrum:
                    spectrumContent
                case .effects:
                    effectsContent
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("MacMixer Studio")
                    .font(.system(size: 28, weight: .bold))
                Text("Professional audio workstation controls")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            Spacer()

            // Master level
            HStack(spacing: 12) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Master")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(masterDB)
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                }
                StereoVUMeterView(
                    leftLevel: viewModel.inputLevel,
                    rightLevel: viewModel.outputLevel,
                    orientation: .vertical
                )
                .frame(width: 20, height: 40)
            }

            TierBadgeView(tier: .studio)
        }
    }

    private var tabBar: some View {
        HStack(spacing: 2) {
            ForEach(StudioTab.allCases) { tab in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selectedTab = tab
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 11, weight: .medium))
                        Text(tab.rawValue)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(selectedTab == tab ? .white : .secondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 7)
                    .background {
                        if selectedTab == tab {
                            Capsule()
                                .fill(Color.studioTier)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(.quaternary.opacity(0.5), in: Capsule())
    }

    // MARK: - Mixer

    private var mixerContent: some View {
        VStack(spacing: 20) {
            MixerBoardView(channels: $viewModel.channels)
                .padding(.horizontal, 24)

            // Master section
            HStack(spacing: 16) {
                // Master EQ
                VStack(alignment: .leading, spacing: 12) {
                    Label("Master EQ", systemImage: "waveform")
                        .font(.system(size: 14, weight: .semibold))

                    ParametricEQView(
                        bands: $speakerVM.eqBands,
                        isEnabled: true,
                        onPresetSelected: { speakerVM.selectPreset($0) }
                    )
                }
                .card()

                // Master Dynamics
                VStack(alignment: .leading, spacing: 12) {
                    Label("Master Limiter", systemImage: "rectangle.compress.vertical")
                        .font(.system(size: 14, weight: .semibold))

                    HStack(spacing: 20) {
                        KnobControl(
                            value: $speakerVM.limiterThreshold,
                            range: -20...0,
                            label: "Ceiling",
                            format: "%.1f",
                            suffix: " dB",
                            size: 52,
                            accentColor: .studioTier
                        )

                        VStack(spacing: 8) {
                            Text("Gain Reduction")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(.secondary)
                            VUMeterView(level: 0.3)
                        }
                    }

                    Toggle("Limiter Active", isOn: $speakerVM.limiterEnabled)
                        .toggleStyle(.switch)
                        .controlSize(.small)
                }
                .card()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    // MARK: - Spectrum

    private var spectrumContent: some View {
        VStack(spacing: 20) {
            SpectrumAnalyzerView(data: viewModel.spectrumData)
                .frame(height: 300)
                .card()

            HStack(spacing: 16) {
                // Input Spectrum Info
                VStack(alignment: .leading, spacing: 8) {
                    Label("Input Analysis", systemImage: "mic")
                        .font(.system(size: 14, weight: .semibold))

                    HStack(spacing: 16) {
                        statItem(label: "Peak", value: String(format: "%.1f dB", peakDB(viewModel.inputLevel)))
                        statItem(label: "RMS", value: String(format: "%.1f dB", rmsDB(viewModel.inputLevel)))
                        statItem(label: "Crest", value: String(format: "%.1f dB", 3.0))
                    }

                    VUMeterView(level: viewModel.inputLevel)
                }
                .card()

                // Output Spectrum Info
                VStack(alignment: .leading, spacing: 8) {
                    Label("Output Analysis", systemImage: "hifispeaker.2")
                        .font(.system(size: 14, weight: .semibold))

                    HStack(spacing: 16) {
                        statItem(label: "Peak", value: String(format: "%.1f dB", peakDB(viewModel.outputLevel)))
                        statItem(label: "RMS", value: String(format: "%.1f dB", rmsDB(viewModel.outputLevel)))
                        statItem(label: "LUFS", value: "-14.0")
                    }

                    VUMeterView(level: viewModel.outputLevel)
                }
                .card()
            }
        }
        .padding(24)
    }

    // MARK: - Effects

    private var effectsContent: some View {
        VStack(spacing: 20) {
            EffectsChainView()
        }
        .padding(24)
    }

    // MARK: - Helpers

    private var masterDB: String {
        let avg = (viewModel.inputLevel + viewModel.outputLevel) / 2
        if avg <= 0 { return "-inf dB" }
        return String(format: "%.1f dB", 20 * log10(avg))
    }

    private func statItem(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.tertiary)
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
        }
    }

    private func peakDB(_ level: Float) -> Float {
        level <= 0 ? -Float.infinity : 20 * log10(level)
    }

    private func rmsDB(_ level: Float) -> Float {
        level <= 0 ? -Float.infinity : 20 * log10(level * 0.707)
    }
}
