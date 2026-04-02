import SwiftUI

/// The sidebar navigation following Apple's macOS design conventions.
struct SidebarView: View {
    @ObservedObject var viewModel: AudioMixerViewModel

    var body: some View {
        List(selection: $viewModel.selectedSection) {
            Section("Audio") {
                ForEach(audioSections) { section in
                    sidebarRow(section)
                }
            }

            Section("Processing") {
                ForEach(processingSections) { section in
                    sidebarRow(section)
                }
            }

            Section("App") {
                sidebarRow(.settings)
            }

            Section {
                tierSection
            }
        }
        .listStyle(.sidebar)
        .frame(minWidth: 180)
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    viewModel.toggleEngine()
                } label: {
                    Image(systemName: viewModel.isEngineRunning ? "stop.circle.fill" : "play.circle.fill")
                        .foregroundStyle(viewModel.isEngineRunning ? .red : .green)
                }
                .help(viewModel.isEngineRunning ? "Stop Audio Engine" : "Start Audio Engine")
            }
        }
    }

    private var audioSections: [AudioMixerViewModel.SidebarSection] {
        [.overview, .microphone, .speakers].filter { $0.isAvailable(in: viewModel.currentTier) }
    }

    private var processingSections: [AudioMixerViewModel.SidebarSection] {
        [.routing, .effects].filter { $0.isAvailable(in: viewModel.currentTier) }
    }

    private func sidebarRow(_ section: AudioMixerViewModel.SidebarSection) -> some View {
        Label(section.rawValue, systemImage: section.icon)
            .tag(section)
    }

    private var tierSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            TierBadgeView(tier: viewModel.currentTier)

            Picker("Mode", selection: $viewModel.currentTier) {
                ForEach(TierLevel.allCases) { tier in
                    Text(tier.displayName).tag(tier)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
        .padding(.vertical, 4)
    }
}
