import Foundation

/// A single audio channel with its mixing parameters.
struct AudioChannel: Identifiable {
    let id: UUID
    var name: String
    var volume: Float         // 0.0 ... 1.0
    var pan: Float            // -1.0 (L) ... 1.0 (R)
    var isMuted: Bool
    var isSolo: Bool
    var peakLevel: Float      // 0.0 ... 1.0, read-only metering
    var rmsLevel: Float       // 0.0 ... 1.0, read-only metering

    // Pro tier
    var eqEnabled: Bool
    var eqBands: [EQBand]
    var compressorEnabled: Bool
    var compressor: CompressorSettings
    var noiseGateEnabled: Bool
    var noiseGate: NoiseGateSettings

    // Studio tier
    var effects: [AudioEffect]
    var sendLevel: Float      // Aux send 0.0 ... 1.0

    init(
        name: String,
        volume: Float = 0.75,
        pan: Float = 0.0,
        channelCount: Int = 1
    ) {
        self.id = UUID()
        self.name = name
        self.volume = volume
        self.pan = pan
        self.isMuted = false
        self.isSolo = false
        self.peakLevel = 0
        self.rmsLevel = 0
        self.eqEnabled = false
        self.eqBands = EQBand.defaultBands
        self.compressorEnabled = false
        self.compressor = .default
        self.noiseGateEnabled = false
        self.noiseGate = .default
        self.effects = []
        self.sendLevel = 0
    }
}

// MARK: - EQ

struct EQBand: Identifiable {
    let id: UUID
    var frequency: Float    // Hz
    var gain: Float         // dB, -24 ... +24
    var q: Float            // 0.1 ... 10
    var type: EQBandType

    enum EQBandType: String, CaseIterable, Identifiable {
        case lowShelf = "Low Shelf"
        case parametric = "Parametric"
        case highShelf = "High Shelf"
        case lowPass = "Low Pass"
        case highPass = "High Pass"
        case notch = "Notch"

        var id: String { rawValue }
    }

    static var defaultBands: [EQBand] {
        [
            EQBand(id: UUID(), frequency: 80, gain: 0, q: 0.7, type: .lowShelf),
            EQBand(id: UUID(), frequency: 250, gain: 0, q: 1.0, type: .parametric),
            EQBand(id: UUID(), frequency: 1000, gain: 0, q: 1.0, type: .parametric),
            EQBand(id: UUID(), frequency: 4000, gain: 0, q: 1.0, type: .parametric),
            EQBand(id: UUID(), frequency: 12000, gain: 0, q: 0.7, type: .highShelf),
        ]
    }
}

// MARK: - Compressor

struct CompressorSettings {
    var threshold: Float    // dB, -60 ... 0
    var ratio: Float        // 1:1 ... 20:1
    var attack: Float       // ms, 0.1 ... 200
    var release: Float      // ms, 10 ... 2000
    var makeupGain: Float   // dB, 0 ... 40
    var knee: Float         // dB, 0 ... 20

    static let `default` = CompressorSettings(
        threshold: -20,
        ratio: 4,
        attack: 10,
        release: 100,
        makeupGain: 0,
        knee: 6
    )
}

// MARK: - Noise Gate

struct NoiseGateSettings {
    var threshold: Float    // dB, -80 ... 0
    var attack: Float       // ms
    var hold: Float         // ms
    var release: Float      // ms

    static let `default` = NoiseGateSettings(
        threshold: -40,
        attack: 0.5,
        hold: 50,
        release: 100
    )
}

// MARK: - Effects (Studio)

struct AudioEffect: Identifiable {
    let id: UUID
    var type: EffectType
    var isEnabled: Bool
    var mix: Float          // Dry/Wet 0.0 ... 1.0
    var parameters: [String: Float]

    enum EffectType: String, CaseIterable, Identifiable {
        case reverb = "Reverb"
        case delay = "Delay"
        case chorus = "Chorus"
        case distortion = "Distortion"
        case phaser = "Phaser"
        case flanger = "Flanger"
        case limiter = "Limiter"
        case deEsser = "De-Esser"
        case multibandCompressor = "Multiband Compressor"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .reverb: return "waveform.path"
            case .delay: return "clock.arrow.2.circlepath"
            case .chorus: return "person.3"
            case .distortion: return "waveform.path.badge.minus"
            case .phaser: return "circle.dashed"
            case .flanger: return "wind"
            case .limiter: return "rectangle.compress.vertical"
            case .deEsser: return "textformat"
            case .multibandCompressor: return "chart.bar"
            }
        }
    }

    init(type: EffectType, isEnabled: Bool = true, mix: Float = 0.5) {
        self.id = UUID()
        self.type = type
        self.isEnabled = isEnabled
        self.mix = mix
        self.parameters = [:]
    }
}
