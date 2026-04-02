import SwiftUI

/// Audio routing matrix for the Pro tier - connect inputs to outputs.
struct AudioRoutingView: View {
    @ObservedObject var viewModel: AudioMixerViewModel

    @State private var routes: [AudioRoute] = []
    @State private var showingAddRoute = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Audio Routing", systemImage: "arrow.triangle.branch")
                    .font(.system(size: 14, weight: .semibold))

                Spacer()

                Button {
                    showingAddRoute = true
                } label: {
                    Image(systemName: "plus.circle")
                }
                .buttonStyle(.plain)
            }

            Divider()

            if routes.isEmpty {
                emptyState
            } else {
                routesList
            }

            // Virtual Device Status
            virtualDeviceStatus
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "arrow.triangle.branch")
                .font(.system(size: 28))
                .foregroundStyle(.tertiary)
            Text("No custom routes configured")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            Text("Audio flows through the default input and output devices")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    private var routesList: some View {
        VStack(spacing: 8) {
            ForEach($routes) { $route in
                HStack(spacing: 10) {
                    // Source
                    VStack(alignment: .leading, spacing: 2) {
                        Text("From")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.tertiary)
                        Text(deviceName(for: route.sourceDeviceID))
                            .font(.system(size: 11, weight: .medium))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Arrow
                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(route.isActive ? Color.proTier : .secondary)

                    // Destination
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("To")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundStyle(.tertiary)
                        Text(deviceName(for: route.destinationDeviceID))
                            .font(.system(size: 11, weight: .medium))
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)

                    // Toggle
                    Toggle("", isOn: $route.isActive)
                        .toggleStyle(.switch)
                        .controlSize(.mini)
                        .labelsHidden()
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.quaternary.opacity(0.3))
                )
            }
        }
    }

    private var virtualDeviceStatus: some View {
        HStack(spacing: 10) {
            Image(systemName: viewModel.isDriverInstalled ? "checkmark.circle.fill" : "exclamationmark.circle")
                .foregroundStyle(viewModel.isDriverInstalled ? .green : .orange)

            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.isDriverInstalled ? "Virtual Audio Driver Installed" : "Virtual Audio Driver Required")
                    .font(.system(size: 12, weight: .medium))
                Text(viewModel.isDriverInstalled
                    ? "MacMixer virtual devices are available for routing"
                    : "Install the driver to enable advanced audio routing")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if viewModel.isDriverInstalled {
                Button("Set as Default") {
                    viewModel.activateVirtualDevice()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                .tint(.proTier)
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .stroke(viewModel.isDriverInstalled ? Color.green.opacity(0.3) : Color.orange.opacity(0.3))
        )
    }

    private func deviceName(for id: AudioDeviceID) -> String {
        let allDevices = viewModel.inputDevices + viewModel.outputDevices
        return allDevices.first { $0.id == id }?.name ?? "Unknown"
    }
}
