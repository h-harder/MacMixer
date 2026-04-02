import SwiftUI

/// A full mixer board with multiple channel strips, master bus, and aux sends.
struct MixerBoardView: View {
    @Binding var channels: [AudioChannel]

    @State private var masterVolume: Float = 0.85
    @State private var masterPan: Float = 0.0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Mixer Board", systemImage: "slider.vertical.3")
                    .font(.system(size: 14, weight: .semibold))

                Spacer()

                HStack(spacing: 8) {
                    Button {
                        addChannel()
                    } label: {
                        Label("Add Channel", systemImage: "plus")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button {
                        resetAll()
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    // Channel strips
                    HStack(spacing: 2) {
                        ForEach($channels) { $channel in
                            ChannelStripView(channel: $channel)
                                .contextMenu {
                                    Button("Duplicate") {
                                        duplicateChannel(channel)
                                    }
                                    Button("Reset") {
                                        resetChannel(&channel)
                                    }
                                    Divider()
                                    Button("Remove", role: .destructive) {
                                        channels.removeAll { $0.id == channel.id }
                                    }
                                }
                        }
                    }

                    // Separator
                    Rectangle()
                        .fill(Color.secondary.opacity(0.2))
                        .frame(width: 2)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 8)

                    // Master channel
                    masterStrip
                }
                .padding(.vertical, 4)
            }
        }
        .card()
    }

    // MARK: - Master Strip

    private var masterStrip: some View {
        VStack(spacing: 8) {
            Text("Master")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.studioTier)

            StereoVUMeterView(
                leftLevel: channels.reduce(0) { $0 + $1.peakLevel } / Float(max(1, channels.count)),
                rightLevel: channels.reduce(0) { $0 + $1.peakLevel } / Float(max(1, channels.count)),
                orientation: .vertical
            )
            .frame(height: 120)

            FaderControl(
                value: $masterVolume,
                range: 0...1,
                accentColor: .studioTier
            )
            .frame(height: 140)

            Text(volumeDB(masterVolume))
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundStyle(.secondary)

            KnobControl(
                value: $masterPan,
                range: -1...1,
                label: "Balance",
                size: 32,
                accentColor: .studioTier
            )

            // Master mute
            Button {
                // Toggle master mute
            } label: {
                Text("M")
                    .font(.system(size: 10, weight: .bold))
                    .frame(width: 60, height: 22)
                    .background(Color.knobTrack)
                    .foregroundStyle(.secondary)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }
            .buttonStyle(.plain)
        }
        .padding(10)
        .frame(width: 100)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.studioTier.opacity(0.05))
                .shadow(color: .black.opacity(0.04), radius: 4, y: 1)
        )
    }

    // MARK: - Actions

    private func addChannel() {
        channels.append(AudioChannel(name: "Ch \(channels.count + 1)"))
    }

    private func duplicateChannel(_ channel: AudioChannel) {
        var newChannel = channel
        newChannel = AudioChannel(name: channel.name + " Copy", volume: channel.volume, pan: channel.pan)
        channels.append(newChannel)
    }

    private func resetChannel(_ channel: inout AudioChannel) {
        channel.volume = 0.75
        channel.pan = 0.0
        channel.isMuted = false
        channel.isSolo = false
    }

    private func resetAll() {
        masterVolume = 0.85
        masterPan = 0.0
        for i in channels.indices {
            channels[i].volume = 0.75
            channels[i].pan = 0.0
            channels[i].isMuted = false
            channels[i].isSolo = false
        }
    }

    private func volumeDB(_ volume: Float) -> String {
        if volume == 0 { return "-inf" }
        return String(format: "%.1f dB", 20 * log10(volume))
    }
}
