import SwiftUI

@main
struct MacMixerApp: App {
    @StateObject private var viewModel = AudioMixerViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
                .frame(minWidth: 900, minHeight: 600)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .defaultSize(width: 1100, height: 720)

        Settings {
            SettingsView(viewModel: viewModel)
                .frame(width: 550, height: 600)
        }
    }
}
