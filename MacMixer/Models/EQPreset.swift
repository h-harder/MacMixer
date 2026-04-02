import Foundation

/// Pre-built EQ curves for quick selection.
struct EQPreset: Identifiable, Hashable {
    let id: UUID
    let name: String
    let icon: String
    let bands: [PresetBand]

    struct PresetBand: Hashable {
        let frequency: Float
        let gain: Float
        let q: Float
    }

    static let presets: [EQPreset] = [
        EQPreset(
            id: UUID(), name: "Flat", icon: "line.horizontal.3",
            bands: [
                PresetBand(frequency: 80, gain: 0, q: 0.7),
                PresetBand(frequency: 250, gain: 0, q: 1.0),
                PresetBand(frequency: 1000, gain: 0, q: 1.0),
                PresetBand(frequency: 4000, gain: 0, q: 1.0),
                PresetBand(frequency: 12000, gain: 0, q: 0.7),
            ]
        ),
        EQPreset(
            id: UUID(), name: "Voice Enhance", icon: "mic",
            bands: [
                PresetBand(frequency: 80, gain: -6, q: 0.7),
                PresetBand(frequency: 250, gain: -2, q: 1.0),
                PresetBand(frequency: 1000, gain: 2, q: 1.0),
                PresetBand(frequency: 4000, gain: 5, q: 1.0),
                PresetBand(frequency: 12000, gain: 3, q: 0.7),
            ]
        ),
        EQPreset(
            id: UUID(), name: "Bass Boost", icon: "speaker.wave.3",
            bands: [
                PresetBand(frequency: 80, gain: 8, q: 0.7),
                PresetBand(frequency: 250, gain: 4, q: 1.0),
                PresetBand(frequency: 1000, gain: 0, q: 1.0),
                PresetBand(frequency: 4000, gain: -1, q: 1.0),
                PresetBand(frequency: 12000, gain: 0, q: 0.7),
            ]
        ),
        EQPreset(
            id: UUID(), name: "Treble Boost", icon: "waveform",
            bands: [
                PresetBand(frequency: 80, gain: 0, q: 0.7),
                PresetBand(frequency: 250, gain: -1, q: 1.0),
                PresetBand(frequency: 1000, gain: 1, q: 1.0),
                PresetBand(frequency: 4000, gain: 5, q: 1.0),
                PresetBand(frequency: 12000, gain: 7, q: 0.7),
            ]
        ),
        EQPreset(
            id: UUID(), name: "Podcast", icon: "antenna.radiowaves.left.and.right",
            bands: [
                PresetBand(frequency: 80, gain: -8, q: 0.7),
                PresetBand(frequency: 250, gain: 2, q: 1.0),
                PresetBand(frequency: 1000, gain: 3, q: 1.0),
                PresetBand(frequency: 4000, gain: 4, q: 1.0),
                PresetBand(frequency: 12000, gain: -2, q: 0.7),
            ]
        ),
        EQPreset(
            id: UUID(), name: "Music Listening", icon: "music.note",
            bands: [
                PresetBand(frequency: 80, gain: 4, q: 0.7),
                PresetBand(frequency: 250, gain: 1, q: 1.0),
                PresetBand(frequency: 1000, gain: 0, q: 1.0),
                PresetBand(frequency: 4000, gain: 2, q: 1.0),
                PresetBand(frequency: 12000, gain: 4, q: 0.7),
            ]
        ),
        EQPreset(
            id: UUID(), name: "Noise Reduction", icon: "waveform.path.badge.minus",
            bands: [
                PresetBand(frequency: 80, gain: -10, q: 0.7),
                PresetBand(frequency: 250, gain: -3, q: 1.0),
                PresetBand(frequency: 1000, gain: 0, q: 1.0),
                PresetBand(frequency: 4000, gain: -2, q: 1.0),
                PresetBand(frequency: 12000, gain: -6, q: 0.7),
            ]
        ),
    ]
}
