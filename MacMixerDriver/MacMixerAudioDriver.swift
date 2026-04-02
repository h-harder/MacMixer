import Foundation
import CoreAudio
import AudioToolbox

// MARK: - MacMixer Virtual Audio Driver
//
// This is the scaffold for a CoreAudio AudioServerPlugin (HAL plugin).
// The actual driver must be compiled as a .driver bundle and installed to:
//   /Library/Audio/Plug-Ins/HAL/MacMixerAudio.driver
//
// The plugin creates two virtual audio devices:
//   1. "MacMixer Virtual Microphone" - virtual input device
//   2. "MacMixer Virtual Speaker" - virtual output device
//
// Audio written to the virtual speaker appears on the virtual microphone,
// allowing MacMixer to route and process audio between applications.
//
// Building this driver requires the AudioServerPlugin SDK and must be
// signed with a valid Developer ID for distribution.

// MARK: - Constants

enum MacMixerDriverConstants {
    static let manufacturerName = "MacMixer"
    static let driverBundleID = "com.macmixer.audio.driver"

    // Virtual Microphone (Input)
    static let virtualMicName = "MacMixer Virtual Microphone"
    static let virtualMicUID = "MacMixerVirtualMic"
    static let virtualMicModelUID = "MacMixerVirtualMicModel"

    // Virtual Speaker (Output)
    static let virtualSpeakerName = "MacMixer Virtual Speaker"
    static let virtualSpeakerUID = "MacMixerVirtualSpeaker"
    static let virtualSpeakerModelUID = "MacMixerVirtualSpeakerModel"

    // Audio Format
    static let sampleRate: Float64 = 48000
    static let bitsPerChannel: UInt32 = 32
    static let channelsPerFrame: UInt32 = 2
    static let framesPerPacket: UInt32 = 1
    static let bytesPerFrame: UInt32 = 8  // 2 channels * 4 bytes (32-bit float)
    static let bytesPerPacket: UInt32 = 8

    // Ring buffer
    static let ringBufferFrameCount: UInt32 = 16384
}

// MARK: - Audio Server Plugin Entry Point
//
// When compiled as a HAL plugin, the system calls these C entry points.
// Below is the Swift-side structure that the C shim would call into.

/// Represents the plugin's internal state.
final class MacMixerAudioDriverState {
    static let shared = MacMixerAudioDriverState()

    var isRunning = false
    var sampleRate = MacMixerDriverConstants.sampleRate

    // Ring buffer for passing audio from virtual output to virtual input
    var ringBuffer: UnsafeMutablePointer<Float>?
    var ringBufferFrameCount = MacMixerDriverConstants.ringBufferFrameCount
    var writePosition: UInt64 = 0
    var readPosition: UInt64 = 0

    private init() {
        allocateRingBuffer()
    }

    deinit {
        ringBuffer?.deallocate()
    }

    func allocateRingBuffer() {
        let totalSamples = Int(ringBufferFrameCount * MacMixerDriverConstants.channelsPerFrame)
        ringBuffer = UnsafeMutablePointer<Float>.allocate(capacity: totalSamples)
        ringBuffer?.initialize(repeating: 0, count: totalSamples)
    }

    /// Write audio data from the virtual speaker to the ring buffer.
    func writeToRingBuffer(data: UnsafePointer<Float>, frameCount: UInt32) {
        guard let buffer = ringBuffer else { return }
        let channels = Int(MacMixerDriverConstants.channelsPerFrame)
        let capacity = Int(ringBufferFrameCount)

        for frame in 0..<Int(frameCount) {
            let writeIdx = Int(writePosition % UInt64(capacity)) * channels
            for ch in 0..<channels {
                buffer[writeIdx + ch] = data[frame * channels + ch]
            }
            writePosition += 1
        }
    }

    /// Read audio data from the ring buffer for the virtual microphone.
    func readFromRingBuffer(into data: UnsafeMutablePointer<Float>, frameCount: UInt32) {
        guard let buffer = ringBuffer else { return }
        let channels = Int(MacMixerDriverConstants.channelsPerFrame)
        let capacity = Int(ringBufferFrameCount)

        for frame in 0..<Int(frameCount) {
            let readIdx = Int(readPosition % UInt64(capacity)) * channels
            for ch in 0..<channels {
                data[frame * channels + ch] = buffer[readIdx + ch]
            }
            readPosition += 1
        }
    }

    func start() {
        isRunning = true
        writePosition = 0
        readPosition = 0
        if let buffer = ringBuffer {
            let total = Int(ringBufferFrameCount * MacMixerDriverConstants.channelsPerFrame)
            buffer.initialize(repeating: 0, count: total)
        }
    }

    func stop() {
        isRunning = false
    }
}

// MARK: - AudioStreamBasicDescription Helper

extension MacMixerDriverConstants {
    static var streamFormat: AudioStreamBasicDescription {
        AudioStreamBasicDescription(
            mSampleRate: sampleRate,
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
            mBytesPerPacket: bytesPerPacket,
            mFramesPerPacket: framesPerPacket,
            mBytesPerFrame: bytesPerFrame,
            mChannelsPerFrame: channelsPerFrame,
            mBitsPerChannel: bitsPerChannel,
            mReserved: 0
        )
    }
}
