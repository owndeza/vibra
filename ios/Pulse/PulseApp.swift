import SwiftUI

@main
struct PulseApp: App {
    @StateObject private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appModel)
                .preferredColorScheme(.dark)
                .task { await appModel.connect() }
        }
    }
}

