import SwiftUI
import CoreAudio

/// A picker for selecting audio input or output devices.
struct DeviceSelectorView: View {
    let label: String
    let icon: String
    let devices: [AudioDevice]
    @Binding var selectedID: AudioDeviceID
    var onSelect: ((AudioDeviceID) -> Void)?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)

                Picker("", selection: Binding(
                    get: { selectedID },
                    set: { newID in
                        selectedID = newID
                        onSelect?(newID)
                    }
                )) {
                    ForEach(devices) { device in
                        HStack {
                            Image(systemName: device.icon)
                            Text(device.name)
                            if device.isVirtual {
                                TierBadgeView(tier: .basic, isCompact: true)
                            }
                        }
                        .tag(device.id)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
            }
        }
    }
}
