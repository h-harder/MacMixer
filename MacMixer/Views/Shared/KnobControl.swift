import SwiftUI

/// A rotary knob control following Apple's design language.
struct KnobControl: View {
    @Binding var value: Float
    let range: ClosedRange<Float>
    var label: String = ""
    var format: String = "%.0f"
    var suffix: String = ""
    var size: CGFloat = 48
    var accentColor: Color = .accentColor
    var sensitivity: CGFloat = 200

    @State private var isDragging = false

    private var normalizedValue: CGFloat {
        let range = CGFloat(self.range.upperBound - self.range.lowerBound)
        guard range > 0 else { return 0 }
        return CGFloat(value - self.range.lowerBound) / range
    }

    private var angle: Angle {
        let startAngle = -225.0
        let endAngle = 45.0
        let range = endAngle - startAngle
        return .degrees(startAngle + Double(normalizedValue) * range)
    }

    private var displayValue: String {
        String(format: format, value) + suffix
    }

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // Track arc
                Circle()
                    .trim(from: 0.125, to: 0.875)
                    .rotation(.degrees(90))
                    .stroke(
                        Color.knobTrack,
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: size, height: size)

                // Value arc
                Circle()
                    .trim(from: 0.125, to: 0.125 + 0.75 * normalizedValue)
                    .rotation(.degrees(90))
                    .stroke(
                        accentColor,
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: size, height: size)

                // Knob body
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(nsColor: .controlColor),
                                Color(nsColor: .controlColor).opacity(0.8)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.35
                        )
                    )
                    .frame(width: size * 0.6, height: size * 0.6)
                    .shadow(color: .black.opacity(0.15), radius: 2, y: 1)

                // Indicator line
                Rectangle()
                    .fill(accentColor)
                    .frame(width: 2, height: size * 0.2)
                    .offset(y: -size * 0.18)
                    .rotationEffect(angle)

                // Value display on hover/drag
                if isDragging {
                    Text(displayValue)
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 4))
                        .offset(y: -size * 0.7)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        isDragging = true
                        let delta = Float(-gesture.translation.height / sensitivity)
                        let newValue = value + delta * (range.upperBound - range.lowerBound)
                        value = max(range.lowerBound, min(range.upperBound, newValue))
                    }
                    .onEnded { _ in
                        isDragging = false
                    }
            )

            if !label.isEmpty {
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

/// A slider-style fader control for channel strips.
struct FaderControl: View {
    @Binding var value: Float
    let range: ClosedRange<Float>
    var label: String = ""
    var orientation: Axis = .vertical
    var accentColor: Color = .accentColor

    var body: some View {
        VStack(spacing: 4) {
            if orientation == .vertical {
                verticalFader
            } else {
                horizontalFader
            }

            if !label.isEmpty {
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var verticalFader: some View {
        GeometryReader { geo in
            let normalized = CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound))
            let thumbY = geo.size.height * (1 - normalized)

            ZStack(alignment: .bottom) {
                // Track
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.knobTrack)
                    .frame(width: 4)

                // Fill
                RoundedRectangle(cornerRadius: 2)
                    .fill(accentColor)
                    .frame(width: 4, height: geo.size.height * normalized)

                // dB markings
                ForEach([-60, -40, -20, -10, -6, -3, 0], id: \.self) { db in
                    let dbNorm = CGFloat((Float(db) - range.lowerBound) / (range.upperBound - range.lowerBound))
                    HStack {
                        Text("\(db)")
                            .font(.system(size: 7, design: .monospaced))
                            .foregroundStyle(.tertiary)
                        Rectangle()
                            .fill(Color.secondary.opacity(0.3))
                            .frame(width: 8, height: 0.5)
                    }
                    .position(x: -16, y: geo.size.height * (1 - dbNorm))
                }
            }
            .frame(maxWidth: .infinity)
            .overlay(
                // Thumb
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color(nsColor: .controlColor))
                    .frame(width: 24, height: 12)
                    .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                    .position(x: geo.size.width / 2, y: thumbY)
            )
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let normalized = Float(1 - gesture.location.y / geo.size.height)
                        let clamped = max(0, min(1, normalized))
                        value = range.lowerBound + clamped * (range.upperBound - range.lowerBound)
                    }
            )
        }
        .frame(width: 50)
    }

    private var horizontalFader: some View {
        Slider(value: Binding(
            get: { value },
            set: { value = $0 }
        ), in: range)
        .tint(accentColor)
    }
}
