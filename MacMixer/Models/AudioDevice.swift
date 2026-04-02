import Foundation
import CoreAudio

/// Represents a physical or virtual audio device on the system.
struct AudioDevice: Identifiable, Hashable {
    let id: AudioDeviceID
    let name: String
    let uid: String
    let isInput: Bool
    let isOutput: Bool
    let channelCount: Int
    let sampleRate: Double
    let isVirtual: Bool

    var icon: String {
        if isVirtual {
            return isInput ? "mic.badge.xmark" : "hifispeaker.and.appletv"
        }
        if isInput {
            return "mic"
        }
        return "hifispeaker"
    }

    var typeLabel: String {
        if isInput && isOutput { return "Input / Output" }
        if isInput { return "Input" }
        return "Output"
    }
}

/// Represents the MacMixer virtual device pair.
struct VirtualDevicePair {
    var inputDevice: AudioDevice?
    var outputDevice: AudioDevice?
    var isInstalled: Bool { inputDevice != nil && outputDevice != nil }
}

/// Aggregate device configuration for routing audio.
struct AudioRoute: Identifiable, Hashable {
    let id: UUID
    var name: String
    var sourceDeviceID: AudioDeviceID
    var destinationDeviceID: AudioDeviceID
    var isActive: Bool

    init(name: String, source: AudioDeviceID, destination: AudioDeviceID, isActive: Bool = true) {
        self.id = UUID()
        self.name = name
        self.sourceDeviceID = source
        self.destinationDeviceID = destination
        self.isActive = isActive
    }
}
