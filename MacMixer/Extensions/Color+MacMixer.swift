import SwiftUI

extension Color {
    // MARK: - Tier Colors

    static let basicTier = Color(red: 0.35, green: 0.68, blue: 0.96)   // Soft blue
    static let proTier = Color(red: 0.56, green: 0.40, blue: 0.94)     // Purple
    static let studioTier = Color(red: 0.96, green: 0.52, blue: 0.25)  // Orange

    static func tierColor(for tier: TierLevel) -> Color {
        switch tier {
        case .basic: return .basicTier
        case .pro: return .proTier
        case .studio: return .studioTier
        }
    }

    // MARK: - Audio Meters

    static let meterGreen = Color(red: 0.30, green: 0.85, blue: 0.40)
    static let meterYellow = Color(red: 0.95, green: 0.80, blue: 0.20)
    static let meterRed = Color(red: 0.95, green: 0.25, blue: 0.25)

    // MARK: - UI Surfaces

    static let surfacePrimary = Color(nsColor: .controlBackgroundColor)
    static let surfaceSecondary = Color(nsColor: .windowBackgroundColor)
    static let surfaceTertiary = Color(nsColor: .underPageBackgroundColor)

    // MARK: - Knob & Control

    static let knobTrack = Color.gray.opacity(0.3)
    static let knobFill = Color.accentColor
}

// MARK: - Gradient Helpers

extension LinearGradient {
    static let meterGradient = LinearGradient(
        colors: [.meterGreen, .meterYellow, .meterRed],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let verticalMeterGradient = LinearGradient(
        colors: [.meterRed, .meterYellow, .meterGreen],
        startPoint: .top,
        endPoint: .bottom
    )
}
