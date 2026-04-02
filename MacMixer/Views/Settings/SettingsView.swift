import SwiftUI

/// Settings view for app-wide preferences.
struct SettingsView: View {
    @ObservedObject var viewModel: AudioMixerViewModel
    @AppStorage("launchAtLogin") private var launchAtLogin = false
    @AppStorage("showInMenuBar") private var showInMenuBar = true
    @AppStorage("sampleRate") private var sampleRate = 48000
    @AppStorage("bufferSize") private var bufferSize = 512

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerSection
                generalSection
                audioSection
                virtualDeviceSection
                aboutSection
            }
            .padding(24)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Settings")
                    .font(.system(size: 28, weight: .bold))
                Text("Configure MacMixer preferences")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    // MARK: - General

    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("General", systemImage: "gearshape")
                .font(.system(size: 14, weight: .semibold))

            Divider()

            Toggle("Launch at Login", isOn: $launchAtLogin)
            Toggle("Show in Menu Bar", isOn: $showInMenuBar)

            HStack {
                Text("Default Tier")
                    .font(.system(size: 13))
                Spacer()
                Picker("", selection: $viewModel.currentTier) {
                    ForEach(TierLevel.allCases) { tier in
                        HStack {
                            Image(systemName: tier.icon)
                            Text(tier.displayName)
                        }
                        .tag(tier)
                    }
                }
                .frame(width: 150)
            }
        }
        .card()
    }

    // MARK: - Audio

    private var audioSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Audio Engine", systemImage: "waveform")
                .font(.system(size: 14, weight: .semibold))

            Divider()

            HStack {
                Text("Sample Rate")
                Spacer()
                Picker("", selection: $sampleRate) {
                    Text("44,100 Hz").tag(44100)
                    Text("48,000 Hz").tag(48000)
                    Text("88,200 Hz").tag(88200)
                    Text("96,000 Hz").tag(96000)
                }
                .frame(width: 150)
            }

            HStack {
                Text("Buffer Size")
                Spacer()
                Picker("", selection: $bufferSize) {
                    Text("64 samples").tag(64)
                    Text("128 samples").tag(128)
                    Text("256 samples").tag(256)
                    Text("512 samples").tag(512)
                    Text("1024 samples").tag(1024)
                    Text("2048 samples").tag(2048)
                }
                .frame(width: 150)
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Latency")
                        .font(.system(size: 12, weight: .medium))
                    Text(latencyString)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            HStack(spacing: 12) {
                Circle()
                    .fill(viewModel.isEngineRunning ? Color.meterGreen : Color.secondary)
                    .frame(width: 8, height: 8)
                Text(viewModel.isEngineRunning ? "Engine Running" : "Engine Stopped")
                    .font(.system(size: 12))
                Spacer()
                Button(viewModel.isEngineRunning ? "Stop" : "Start") {
                    viewModel.toggleEngine()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
        }
        .card()
    }

    // MARK: - Virtual Device

    private var virtualDeviceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Virtual Audio Driver", systemImage: "cable.connector")
                .font(.system(size: 14, weight: .semibold))

            Divider()

            HStack(spacing: 10) {
                Image(systemName: viewModel.isDriverInstalled ? "checkmark.circle.fill" : "xmark.circle")
                    .foregroundStyle(viewModel.isDriverInstalled ? .green : .red)
                    .font(.system(size: 16))

                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.isDriverInstalled ? "Driver Installed" : "Driver Not Found")
                        .font(.system(size: 13, weight: .medium))
                    Text(viewModel.isDriverInstalled
                        ? "MacMixer virtual audio devices are available"
                        : "Install the audio driver for virtual device support")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if viewModel.isDriverInstalled {
                    Button("Set as Default") {
                        viewModel.activateVirtualDevice()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            if !viewModel.isDriverInstalled {
                GroupBox {
                    Text(VirtualDeviceService.shared.installationInstructions)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
            }
        }
        .card()
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("About", systemImage: "info.circle")
                .font(.system(size: 14, weight: .semibold))

            Divider()

            HStack(spacing: 16) {
                // App icon placeholder
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [.basicTier, .proTier, .studioTier],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)
                    .overlay(
                        Image(systemName: "waveform.circle.fill")
                            .font(.system(size: 32, weight: .light))
                            .foregroundStyle(.white)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text("MacMixer")
                        .font(.system(size: 16, weight: .bold))
                    Text("Version 1.0.0")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    Text("Full audio control for your Mac")
                        .font(.system(size: 12))
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .card()
    }

    // MARK: - Helpers

    private var latencyString: String {
        let latencyMs = Double(bufferSize) / Double(sampleRate) * 1000
        return String(format: "%.1f ms (%.0f samples at %d Hz)", latencyMs, Double(bufferSize), sampleRate)
    }
}
