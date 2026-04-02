import Foundation

/// The three tiers of MacMixer functionality.
///
/// - **Basic**: Simple, clean controls for everyday users who want quick access
///   to volume, mute, and device selection without complexity.
/// - **Pro**: Advanced per-channel control with parametric EQ, compressor,
///   noise gate, and flexible audio routing for podcasters and streamers.
/// - **Studio**: Full mixer board with multi-band processing, spectrum analysis,
///   effects chains, and virtual soundboard for audio engineers and producers.
enum TierLevel: String, CaseIterable, Identifiable, Codable {
    case basic = "Basic"
    case pro = "Pro"
    case studio = "Studio"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var icon: String {
        switch self {
        case .basic: return "slider.horizontal.3"
        case .pro: return "dial.medium"
        case .studio: return "waveform.path.ecg.rectangle"
        }
    }

    var description: String {
        switch self {
        case .basic:
            return "Simple volume and device controls"
        case .pro:
            return "Per-channel EQ, compression, and routing"
        case .studio:
            return "Full mixer, spectrum analysis, and effects"
        }
    }

    var accentColorName: String {
        switch self {
        case .basic: return "BasicTier"
        case .pro: return "ProTier"
        case .studio: return "StudioTier"
        }
    }
}
