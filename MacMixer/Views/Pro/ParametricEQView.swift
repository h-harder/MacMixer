import SwiftUI

/// Interactive parametric EQ with draggable band nodes and frequency curve.
struct ParametricEQView: View {
    @Binding var bands: [EQBand]
    var isEnabled: Bool
    var onPresetSelected: ((EQPreset) -> Void)?

    @State private var selectedBandID: UUID?

    var body: some View {
        VStack(spacing: 12) {
            // EQ Curve display
            eqCurveView

            // Band controls
            if isEnabled {
                bandControls
            }

            // Presets
            presetPicker
        }
        .opacity(isEnabled ? 1 : 0.4)
    }

    // MARK: - EQ Curve

    private var eqCurveView: some View {
        GeometryReader { geo in
            ZStack {
                // Background grid
                eqGrid(in: geo.size)

                // EQ Curve
                eqCurvePath(in: geo.size)
                    .stroke(
                        Color.proTier,
                        style: StrokeStyle(lineWidth: 2, lineCap: .round)
                    )

                // Fill under curve
                eqCurveFillPath(in: geo.size)
                    .fill(Color.proTier.opacity(0.1))

                // Band nodes
                ForEach(bands) { band in
                    let pos = bandPosition(band, in: geo.size)
                    Circle()
                        .fill(selectedBandID == band.id ? Color.proTier : Color.proTier.opacity(0.7))
                        .frame(width: 14, height: 14)
                        .shadow(color: Color.proTier.opacity(0.4), radius: selectedBandID == band.id ? 6 : 2)
                        .position(pos)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    selectedBandID = band.id
                                    updateBand(band, with: value.location, in: geo.size)
                                }
                        )
                }

                // Frequency labels
                frequencyLabels(in: geo.size)
            }
        }
        .frame(height: 160)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.surfaceTertiary)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Grid

    private func eqGrid(in size: CGSize) -> some View {
        Canvas { context, canvasSize in
            let gridColor = Color.secondary.opacity(0.15)

            // Horizontal lines (gain)
            for db in stride(from: -24, through: 24, by: 6) {
                let y = gainToY(Float(db), in: size.height)
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: canvasSize.width, y: y))
                context.stroke(path, with: .color(gridColor), lineWidth: db == 0 ? 1 : 0.5)
            }

            // Vertical lines (frequency)
            for freq in [100, 1000, 10000] as [Float] {
                let x = freqToX(freq, in: size.width)
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: canvasSize.height))
                context.stroke(path, with: .color(gridColor), lineWidth: 0.5)
            }
        }
    }

    private func frequencyLabels(in size: CGSize) -> some View {
        ZStack {
            ForEach([("100", 100), ("1k", 1000), ("10k", 10000)] as [(String, Float)], id: \.0) { label, freq in
                Text(label)
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .position(x: freqToX(freq, in: size.width), y: size.height - 8)
            }

            ForEach([-12, 0, 12], id: \.self) { db in
                Text("\(db > 0 ? "+" : "")\(db)")
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .position(x: 16, y: gainToY(Float(db), in: size.height))
            }
        }
    }

    // MARK: - Curve Path

    private func eqCurvePath(in size: CGSize) -> Path {
        var path = Path()
        let steps = 200

        for i in 0...steps {
            let x = CGFloat(i) / CGFloat(steps) * size.width
            let freq = xToFreq(x, in: size.width)
            let gain = calculateGainAt(frequency: freq)
            let y = gainToY(gain, in: size.height)

            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        return path
    }

    private func eqCurveFillPath(in size: CGSize) -> Path {
        var path = eqCurvePath(in: size)
        path.addLine(to: CGPoint(x: size.width, y: size.height / 2))
        path.addLine(to: CGPoint(x: 0, y: size.height / 2))
        path.closeSubpath()
        return path
    }

    // MARK: - Band Controls

    private var bandControls: some View {
        HStack(spacing: 16) {
            ForEach($bands) { $band in
                VStack(spacing: 6) {
                    Text(band.type.rawValue)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 10) {
                        KnobControl(
                            value: $band.frequency,
                            range: 20...20000,
                            label: "Freq",
                            format: freqFormat(band.frequency),
                            suffix: band.frequency >= 1000 ? "k" : "",
                            size: 32,
                            accentColor: .proTier
                        )
                        KnobControl(
                            value: $band.gain,
                            range: -24...24,
                            label: "Gain",
                            format: "%.1f",
                            suffix: " dB",
                            size: 32,
                            accentColor: .proTier
                        )
                        KnobControl(
                            value: $band.q,
                            range: 0.1...10,
                            label: "Q",
                            format: "%.1f",
                            size: 32,
                            accentColor: .proTier
                        )
                    }
                }
            }
        }
    }

    private var presetPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(EQPreset.presets) { preset in
                    Button {
                        onPresetSelected?(preset)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: preset.icon)
                                .font(.system(size: 10))
                            Text(preset.name)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.quaternary.opacity(0.5), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Math Helpers

    private func freqToX(_ freq: Float, in width: CGFloat) -> CGFloat {
        let logMin = log10(Float(20))
        let logMax = log10(Float(20000))
        let logFreq = log10(freq)
        return CGFloat((logFreq - logMin) / (logMax - logMin)) * width
    }

    private func xToFreq(_ x: CGFloat, in width: CGFloat) -> Float {
        let logMin = log10(Float(20))
        let logMax = log10(Float(20000))
        let norm = Float(x / width)
        return pow(10, logMin + norm * (logMax - logMin))
    }

    private func gainToY(_ gain: Float, in height: CGFloat) -> CGFloat {
        let normalized = CGFloat((-gain + 24) / 48) // -24..+24 -> 0..1
        return normalized * height
    }

    private func bandPosition(_ band: EQBand, in size: CGSize) -> CGPoint {
        CGPoint(
            x: freqToX(band.frequency, in: size.width),
            y: gainToY(band.gain, in: size.height)
        )
    }

    private func updateBand(_ band: EQBand, with location: CGPoint, in size: CGSize) {
        guard let index = bands.firstIndex(where: { $0.id == band.id }) else { return }
        let freq = xToFreq(location.x, in: size.width)
        let gain = Float(24 - (location.y / size.height) * 48)
        bands[index].frequency = max(20, min(20000, freq))
        bands[index].gain = max(-24, min(24, gain))
    }

    private func calculateGainAt(frequency: Float) -> Float {
        bands.reduce(Float(0)) { total, band in
            let ratio = log2(frequency / band.frequency)
            let exponent = -0.5 * pow(ratio * band.q, 2)
            return total + band.gain * exp(exponent)
        }
    }

    private func freqFormat(_ freq: Float) -> String {
        freq >= 1000 ? "%.1f" : "%.0f"
    }
}
