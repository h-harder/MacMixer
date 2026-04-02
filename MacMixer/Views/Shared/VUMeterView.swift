import SwiftUI

/// A native-feeling VU meter with peak hold and color-coded segments.
struct VUMeterView: View {
    let level: Float
    var orientation: Orientation = .horizontal
    var showLabel: Bool = true

    enum Orientation {
        case horizontal, vertical
    }

    private var normalizedLevel: CGFloat {
        CGFloat(max(0, min(1, level)))
    }

    private var dbLabel: String {
        if level <= 0 { return "-inf" }
        let db = 20 * log10(level)
        return String(format: "%.0f dB", db)
    }

    var body: some View {
        Group {
            switch orientation {
            case .horizontal:
                horizontalMeter
            case .vertical:
                verticalMeter
            }
        }
    }

    private var horizontalMeter: some View {
        VStack(alignment: .leading, spacing: 2) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Track
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.knobTrack)

                    // Fill
                    RoundedRectangle(cornerRadius: 3)
                        .fill(meterColor)
                        .frame(width: geo.size.width * normalizedLevel)
                        .animation(.linear(duration: 0.05), value: normalizedLevel)

                    // Segment markers
                    HStack(spacing: 0) {
                        ForEach(0..<20, id: \.self) { i in
                            if i > 0 {
                                Rectangle()
                                    .fill(Color.surfaceSecondary.opacity(0.5))
                                    .frame(width: 1)
                            }
                            Spacer()
                        }
                    }
                }
            }
            .frame(height: 8)

            if showLabel {
                Text(dbLabel)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var verticalMeter: some View {
        HStack(spacing: 2) {
            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.knobTrack)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(verticalMeterColor)
                        .frame(height: geo.size.height * normalizedLevel)
                        .animation(.linear(duration: 0.05), value: normalizedLevel)

                    // Segment markers
                    VStack(spacing: 0) {
                        ForEach(0..<20, id: \.self) { i in
                            if i > 0 {
                                Rectangle()
                                    .fill(Color.surfaceSecondary.opacity(0.5))
                                    .frame(height: 1)
                            }
                            Spacer()
                        }
                    }
                }
            }
            .frame(width: 6)

            if showLabel {
                Text(dbLabel)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .rotationEffect(.degrees(-90))
                    .fixedSize()
            }
        }
    }

    private var meterColor: LinearGradient {
        .meterGradient
    }

    private var verticalMeterColor: LinearGradient {
        .verticalMeterGradient
    }
}

/// Stereo VU meter pair.
struct StereoVUMeterView: View {
    let leftLevel: Float
    let rightLevel: Float
    var orientation: VUMeterView.Orientation = .horizontal

    var body: some View {
        switch orientation {
        case .horizontal:
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Text("L")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .frame(width: 12)
                    VUMeterView(level: leftLevel, orientation: .horizontal, showLabel: false)
                }
                HStack(spacing: 4) {
                    Text("R")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .frame(width: 12)
                    VUMeterView(level: rightLevel, orientation: .horizontal, showLabel: false)
                }
            }
        case .vertical:
            HStack(spacing: 4) {
                VStack(spacing: 2) {
                    VUMeterView(level: leftLevel, orientation: .vertical, showLabel: false)
                    Text("L")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
                VStack(spacing: 2) {
                    VUMeterView(level: rightLevel, orientation: .vertical, showLabel: false)
                    Text("R")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
