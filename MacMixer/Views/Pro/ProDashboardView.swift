import SwiftUI

/// The Pro tier dashboard - per-channel mixing with EQ, compression, and routing.
struct ProDashboardView: View {
    @ObservedObject var viewModel: AudioMixerViewModel
    @StateObject private var micVM = MicrophoneViewModel()
    @StateObject private var speakerVM = SpeakerViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                headerSection

                // Channel Strips
                channelStripsSection

                // EQ Section
                eqSection

                // Dynamics Section
                dynamicsSection

                // Routing
                routingSection
            }
            .padding(24)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("MacMixer Pro")
                    .font(.system(size: 28, weight: .bold))
                Text("Advanced per-channel audio control")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            TierBadgeView(tier: .pro)
        }
    }

    // MARK: - Channel Strips

    private var channelStripsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Channel Mixer", systemImage: "slider.vertical.3")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Button {
                    viewModel.addChannel(name: "Channel \(viewModel.channels.count + 1)")
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.plain)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach($viewModel.channels) { $channel in
                        ChannelStripView(channel: $channel)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .card()
    }

    // MARK: - EQ

    private var eqSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Parametric EQ", systemImage: "waveform")
                    .font(.system(size: 14, weight: .semibold))

                Spacer()

                Toggle("", isOn: $micVM.eqEnabled)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .labelsHidden()
                    .onChange(of: micVM.eqEnabled) { _, _ in
                        micVM.toggleEQ()
                    }
            }

            ParametricEQView(
                bands: $micVM.eqBands,
                isEnabled: micVM.eqEnabled,
                onPresetSelected: { micVM.selectPreset($0) }
            )
        }
        .card()
    }

    // MARK: - Dynamics

    private var dynamicsSection: some View {
        HStack(spacing: 16) {
            // Compressor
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
                    compressorControls
                }
            }
            .card()

            // Noise Gate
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
                    noiseGateControls
                }
            }
            .card()
        }
    }

    private var compressorControls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 20) {
                KnobControl(
                    value: $micVM.compressor.threshold,
                    range: -60...0,
                    label: "Threshold",
                    format: "%.0f",
                    suffix: " dB",
                    size: 44,
                    accentColor: .proTier
                )
                KnobControl(
                    value: $micVM.compressor.ratio,
                    range: 1...20,
                    label: "Ratio",
                    format: "%.1f",
                    suffix: ":1",
                    size: 44,
                    accentColor: .proTier
                )
                KnobControl(
                    value: $micVM.compressor.attack,
                    range: 0.1...200,
                    label: "Attack",
                    format: "%.1f",
                    suffix: " ms",
                    size: 44,
                    accentColor: .proTier
                )
                KnobControl(
                    value: $micVM.compressor.release,
                    range: 10...2000,
                    label: "Release",
                    format: "%.0f",
                    suffix: " ms",
                    size: 44,
                    accentColor: .proTier
                )
            }
            HStack(spacing: 20) {
                KnobControl(
                    value: $micVM.compressor.makeupGain,
                    range: 0...40,
                    label: "Makeup",
                    format: "%.1f",
                    suffix: " dB",
                    size: 44,
                    accentColor: .proTier
                )
                KnobControl(
                    value: $micVM.compressor.knee,
                    range: 0...20,
                    label: "Knee",
                    format: "%.1f",
                    suffix: " dB",
                    size: 44,
                    accentColor: .proTier
                )
            }
        }
    }

    private var noiseGateControls: some View {
        HStack(spacing: 20) {
            KnobControl(
                value: $micVM.noiseGate.threshold,
                range: -80...0,
                label: "Threshold",
                format: "%.0f",
                suffix: " dB",
                size: 44,
                accentColor: .proTier
            )
            KnobControl(
                value: $micVM.noiseGate.attack,
                range: 0.1...50,
                label: "Attack",
                format: "%.1f",
                suffix: " ms",
                size: 44,
                accentColor: .proTier
            )
            KnobControl(
                value: $micVM.noiseGate.hold,
                range: 1...500,
                label: "Hold",
                format: "%.0f",
                suffix: " ms",
                size: 44,
                accentColor: .proTier
            )
            KnobControl(
                value: $micVM.noiseGate.release,
                range: 10...1000,
                label: "Release",
                format: "%.0f",
                suffix: " ms",
                size: 44,
                accentColor: .proTier
            )
        }
    }

    // MARK: - Routing

    private var routingSection: some View {
        AudioRoutingView(viewModel: viewModel)
            .card()
    }
}
