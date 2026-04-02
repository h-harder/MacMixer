import SwiftUI

/// A vertical channel strip with fader, pan, mute/solo, and metering.
struct ChannelStripView: View {
    @Binding var channel: AudioChannel

    var body: some View {
        VStack(spacing: 8) {
            // Channel name
            Text(channel.name)
                .font(.system(size: 10, weight: .semibold))
                .lineLimit(1)
                .frame(width: 70)

            // VU Meter (vertical)
            VUMeterView(
                level: channel.peakLevel,
                orientation: .vertical,
                showLabel: false
            )
            .frame(height: 120)

            // Fader
            FaderControl(
                value: $channel.volume,
                range: 0...1,
                accentColor: .proTier
            )
            .frame(height: 140)

            // Volume readout
            Text(volumeDB)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundStyle(.secondary)

            // Pan knob
            KnobControl(
                value: $channel.pan,
                range: -1...1,
                label: "Pan",
                format: panFormat,
                size: 32,
                accentColor: .proTier
            )

            // Mute / Solo
            HStack(spacing: 4) {
                Button {
                    channel.isMuted.toggle()
                } label: {
                    Text("M")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 28, height: 22)
                        .background(channel.isMuted ? Color.meterRed : Color.knobTrack)
                        .foregroundStyle(channel.isMuted ? .white : .secondary)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)

                Button {
                    channel.isSolo.toggle()
                } label: {
                    Text("S")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 28, height: 22)
                        .background(channel.isSolo ? Color.meterYellow : Color.knobTrack)
                        .foregroundStyle(channel.isSolo ? .black : .secondary)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .frame(width: 90)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.background.opacity(0.6))
                .shadow(color: .black.opacity(0.04), radius: 4, y: 1)
        )
    }

    private var volumeDB: String {
        if channel.volume == 0 { return "-inf dB" }
        let db = 20 * log10(channel.volume)
        return String(format: "%.1f dB", db)
    }

    private var panFormat: String {
        if abs(channel.pan) < 0.05 { return "C" }
        return channel.pan < 0 ? "%.0fL" : "%.0fR"
    }
}
