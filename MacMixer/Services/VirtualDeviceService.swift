import Foundation
import CoreAudio

/// Manages the MacMixer virtual audio device (AudioServerPlugin-based).
///
/// The virtual device acts as both an input and output, allowing apps to
/// send audio to MacMixer (virtual speaker) and receive processed audio
/// from MacMixer (virtual microphone).
final class VirtualDeviceService: ObservableObject {
    static let shared = VirtualDeviceService()

    @Published var isDriverInstalled = false
    @Published var virtualDevices = VirtualDevicePair()

    private let driverBundleID = "com.macmixer.audio.driver"
    private let driverPath = "/Library/Audio/Plug-Ins/HAL/MacMixerAudio.driver"

    init() {
        checkDriverStatus()
    }

    // MARK: - Driver Status

    func checkDriverStatus() {
        let fileManager = FileManager.default
        isDriverInstalled = fileManager.fileExists(atPath: driverPath)

        if isDriverInstalled {
            findVirtualDevices()
        }
    }

    /// Searches system audio devices for our virtual device pair.
    func findVirtualDevices() {
        let devices = AudioDeviceService.shared
        devices.refreshDevices()

        virtualDevices.inputDevice = devices.inputDevices.first { $0.isVirtual }
        virtualDevices.outputDevice = devices.outputDevices.first { $0.isVirtual }
    }

    /// Sets MacMixer virtual devices as system defaults.
    func activateAsDefault() {
        let deviceService = AudioDeviceService.shared

        if let input = virtualDevices.inputDevice {
            deviceService.setDefaultDevice(input.id, forInput: true)
        }
        if let output = virtualDevices.outputDevice {
            deviceService.setDefaultDevice(output.id, forInput: false)
        }
    }

    /// Restores original default devices.
    func deactivate() {
        // Store and restore previous defaults - for now just refresh
        AudioDeviceService.shared.refreshDevices()
    }

    // MARK: - Installation

    var installationInstructions: String {
        """
        To install the MacMixer virtual audio driver:

        1. Open Terminal
        2. Run: sudo cp -R MacMixerAudio.driver /Library/Audio/Plug-Ins/HAL/
        3. Run: sudo launchctl kickstart -kp system/com.apple.audio.coreaudiod
        4. Restart MacMixer

        The driver requires macOS 14.0 or later and must be approved
        in System Settings > Privacy & Security.
        """
    }
}
