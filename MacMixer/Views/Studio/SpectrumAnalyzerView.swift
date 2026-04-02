import SwiftUI

/// Real-time spectrum analyzer with multiple display modes.
struct SpectrumAnalyzerView: View {
    let data: [Float]

    @State private var displayMode: DisplayMode = .bars
    @State private var smoothedData: [Float] = Array(repeating: 0, count: 256)

    enum DisplayMode: String, CaseIterable, Identifiable {
        case bars = "Bars"
        case line = "Line"
        case fill = "Fill"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .bars: return "chart.bar"
            case .line: return "waveform.path"
            case .fill: return "chart.line.uptrend.xyaxis"
            }
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Label("Spectrum Analyzer", systemImage: "waveform.path.ecg.rectangle")
                    .font(.system(size: 14, weight: .semibold))

                Spacer()

                // Display mode picker
                Picker("", selection: $displayMode) {
                    ForEach(DisplayMode.allCases) { mode in
                        Image(systemName: mode.icon).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 140)
            }

            // Spectrum Display
            GeometryReader { geo in
                ZStack {
                    // Background grid
                    spectrumGrid(in: geo.size)

                    // Spectrum visualization
                    switch displayMode {
                    case .bars:
                        barsView(in: geo.size)
                    case .line:
                        lineView(in: geo.size)
                    case .fill:
                        fillView(in: geo.size)
                    }

                    // Frequency labels
                    spectrumLabels(in: geo.size)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.surfaceTertiary)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .onChange(of: data) { _, newData in
            // Smooth the data
            for i in smoothedData.indices {
                if i < newData.count {
                    smoothedData[i] = smoothedData[i] * 0.7 + newData[i] * 0.3
                }
            }
        }
    }

    // MARK: - Bars

    private func barsView(in size: CGSize) -> some View {
        Canvas { context, canvasSize in
            let barCount = 64
            let barWidth = canvasSize.width / CGFloat(barCount) - 1
            let binSize = smoothedData.count / barCount

            for i in 0..<barCount {
                let startIdx = i * binSize
                let endIdx = min(startIdx + binSize, smoothedData.count)
                let value = smoothedData[startIdx..<endIdx].max() ?? 0

                let height = CGFloat(value) * canvasSize.height
                let x = CGFloat(i) * (barWidth + 1)
                let y = canvasSize.height - height

                let rect = CGRect(x: x, y: y, width: barWidth, height: height)

                let gradient = Gradient(colors: [
                    barColor(for: value),
                    barColor(for: value).opacity(0.6)
                ])

                context.fill(
                    Path(roundedRect: rect, cornerRadius: 1),
                    with: .linearGradient(gradient, startPoint: CGPoint(x: 0, y: y), endPoint: CGPoint(x: 0, y: canvasSize.height))
                )
            }
        }
    }

    // MARK: - Line

    private func lineView(in size: CGSize) -> some View {
        Canvas { context, canvasSize in
            var path = Path()
            let step = canvasSize.width / CGFloat(smoothedData.count)

            for (index, value) in smoothedData.enumerated() {
                let x = CGFloat(index) * step
                let y = canvasSize.height * (1 - CGFloat(value))

                if index == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }

            context.stroke(
                path,
                with: .color(.studioTier),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
            )
        }
    }

    // MARK: - Fill

    private func fillView(in size: CGSize) -> some View {
        Canvas { context, canvasSize in
            var path = Path()
            let step = canvasSize.width / CGFloat(smoothedData.count)

            path.move(to: CGPoint(x: 0, y: canvasSize.height))

            for (index, value) in smoothedData.enumerated() {
                let x = CGFloat(index) * step
                let y = canvasSize.height * (1 - CGFloat(value))
                path.addLine(to: CGPoint(x: x, y: y))
            }

            path.addLine(to: CGPoint(x: canvasSize.width, y: canvasSize.height))
            path.closeSubpath()

            let gradient = Gradient(colors: [
                Color.studioTier.opacity(0.6),
                Color.studioTier.opacity(0.1)
            ])

            context.fill(
                path,
                with: .linearGradient(gradient, startPoint: .init(x: 0, y: 0), endPoint: .init(x: 0, y: canvasSize.height))
            )

            // Stroke on top
            var linePath = Path()
            linePath.move(to: CGPoint(x: 0, y: canvasSize.height * (1 - CGFloat(smoothedData.first ?? 0))))
            for (index, value) in smoothedData.enumerated() {
                let x = CGFloat(index) * step
                let y = canvasSize.height * (1 - CGFloat(value))
                linePath.addLine(to: CGPoint(x: x, y: y))
            }

            context.stroke(
                linePath,
                with: .color(.studioTier),
                style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
            )
        }
    }

    // MARK: - Grid & Labels

    private func spectrumGrid(in size: CGSize) -> some View {
        Canvas { context, canvasSize in
            let gridColor = Color.secondary.opacity(0.1)

            // Horizontal dB lines
            for i in 0..<5 {
                let y = canvasSize.height * CGFloat(i) / 4
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: canvasSize.width, y: y))
                context.stroke(path, with: .color(gridColor), lineWidth: 0.5)
            }

            // Vertical frequency lines
            for freq in [100, 200, 500, 1000, 2000, 5000, 10000, 20000] as [Float] {
                let x = freqToX(freq, width: canvasSize.width)
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: canvasSize.height))
                context.stroke(path, with: .color(gridColor), lineWidth: 0.5)
            }
        }
    }

    private func spectrumLabels(in size: CGSize) -> some View {
        ZStack {
            // Frequency labels
            ForEach(
                [("100", Float(100)), ("1k", Float(1000)), ("10k", Float(10000))] as [(String, Float)],
                id: \.0
            ) { label, freq in
                Text(label)
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .position(x: freqToX(freq, width: size.width), y: size.height - 8)
            }

            // dB labels
            ForEach([0, -20, -40, -60], id: \.self) { db in
                let y = size.height * (1 - CGFloat(db + 60) / 60)
                Text("\(db)")
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .position(x: 14, y: y)
            }
        }
    }

    // MARK: - Helpers

    private func freqToX(_ freq: Float, width: CGFloat) -> CGFloat {
        let logMin = log10(Float(20))
        let logMax = log10(Float(20000))
        let logFreq = log10(freq)
        return CGFloat((logFreq - logMin) / (logMax - logMin)) * width
    }

    private func barColor(for value: Float) -> Color {
        if value > 0.85 { return .meterRed }
        if value > 0.6 { return .meterYellow }
        return .studioTier
    }
}
