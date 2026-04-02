import SwiftUI

/// A clean, simple volume slider with icon and label.
struct SimpleVolumeControl: View {
    @Binding var volume: Float
    var icon: String = "speaker.wave.2"
    var label: String = "Volume"

    private var percentage: String {
        "\(Int(volume * 100))%"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(percentage)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                Image(systemName: volumeIcon)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .frame(width: 16)

                Slider(
                    value: Binding(
                        get: { volume },
                        set: { volume = $0 }
                    ),
                    in: 0...1
                )
                .tint(.accentColor)

                Image(systemName: "speaker.wave.3.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .frame(width: 16)
            }
        }
    }

    private var volumeIcon: String {
        if volume == 0 { return "speaker.slash" }
        if volume < 0.33 { return "speaker" }
        if volume < 0.66 { return "speaker.wave.1" }
        return "speaker.wave.2"
    }
}
