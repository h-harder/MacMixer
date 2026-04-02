import SwiftUI

/// The Basic tier dashboard - clean, simple controls for everyday use.
struct BasicDashboardView: View {
    @ObservedObject var viewModel: AudioMixerViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                headerSection

                // Quick Status
                statusCard

                // Volume Controls
                HStack(spacing: 16) {
                    microphoneCard
                    speakerCard
                }

                // Device Selection
                deviceSelectionCard

                // EQ Presets
                eqPresetsCard
            }
            .padding(24)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("MacMixer")
                    .font(.system(size: 28, weight: .bold))
                Text("Simple audio control for your Mac")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            TierBadgeView(tier: .basic)
        }
    }

    // MARK: - Status

    private var statusCard: some View {
        HStack(spacing: 16) {
            // Engine Status
            HStack(spacing: 8) {
                Circle()
                    .fill(viewModel.isEngineRunning ? Color.meterGreen : Color.secondary)
                    .frame(width: 8, height: 8)
                Text(viewModel.isEngineRunning ? "Audio Engine Active" : "Audio Engine Inactive")
                    .font(.system(size: 13, weight: .medium))
            }

            Spacer()

            Button {
                viewModel.toggleEngine()
            } label: {
                Text(viewModel.isEngineRunning ? "Stop" : "Start")
                    .font(.system(size: 12, weight: .semibold))
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .card()
    }

    // MARK: - Microphone

    private var microphoneCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Microphone", systemImage: "mic")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Button {
                    viewModel.toggleInputMute()
                } label: {
                    let muted = viewModel.channels.first(where: { $0.name == "Microphone" })?.isMuted ?? false
                    Image(systemName: muted ? "mic.slash.fill" : "mic.fill")
                        .foregroundStyle(muted ? .red : .primary)
                }
                .buttonStyle(.plain)
            }

            VUMeterView(level: viewModel.inputLevel)

            SimpleVolumeControl(
                volume: Binding(
                    get: { viewModel.channels.first(where: { $0.name == "Microphone" })?.volume ?? 0.75 },
                    set: { viewModel.setInputVolume($0) }
                ),
                icon: "mic",
                label: "Input Volume"
            )
        }
        .card()
    }

    // MARK: - Speakers

    private var speakerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Speakers", systemImage: "hifispeaker.2")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Button {
                    viewModel.toggleOutputMute()
                } label: {
                    let muted = viewModel.channels.first(where: { $0.name == "System Audio" })?.isMuted ?? false
                    Image(systemName: muted ? "speaker.slash.fill" : "speaker.wave.3.fill")
                        .foregroundStyle(muted ? .red : .primary)
                }
                .buttonStyle(.plain)
            }

            VUMeterView(level: viewModel.outputLevel)

            SimpleVolumeControl(
                volume: Binding(
                    get: { viewModel.channels.first(where: { $0.name == "System Audio" })?.volume ?? 0.75 },
                    set: { viewModel.setOutputVolume($0) }
                ),
                icon: "speaker.wave.2",
                label: "Output Volume"
            )
        }
        .card()
    }

    // MARK: - Device Selection

    private var deviceSelectionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Audio Devices", systemImage: "cable.connector")
                .font(.system(size: 14, weight: .semibold))

            Divider()

            DeviceSelectorView(
                label: "Input Device",
                icon: "mic",
                devices: viewModel.inputDevices,
                selectedID: $viewModel.selectedInputID,
                onSelect: { viewModel.selectInputDevice($0) }
            )

            DeviceSelectorView(
                label: "Output Device",
                icon: "hifispeaker",
                devices: viewModel.outputDevices,
                selectedID: $viewModel.selectedOutputID,
                onSelect: { viewModel.selectOutputDevice($0) }
            )
        }
        .card()
    }

    // MARK: - EQ Presets

    private var eqPresetsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Quick EQ", systemImage: "slider.horizontal.3")
                .font(.system(size: 14, weight: .semibold))

            Divider()

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: 10) {
                ForEach(EQPreset.presets) { preset in
                    Button {
                        AudioEngineService.shared.applyPreset(preset)
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: preset.icon)
                                .font(.system(size: 20))
                            Text(preset.name)
                                .font(.system(size: 10, weight: .medium))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .card()
    }
}
