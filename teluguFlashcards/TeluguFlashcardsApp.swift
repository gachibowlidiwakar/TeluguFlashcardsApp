import SwiftUI

@main
struct TeluguFlashcardsApp: App {
    @State private var model = AppModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
        }
        .onChange(of: scenePhase) { _, phase in
            // Save whenever the app leaves the foreground.
            if phase != .active { model.store.save() }
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Group {
            if let message = model.loadError {
                ErrorView(message: message)
            } else {
                HomeView()
            }
        }
        // nil follows the system; the dark-mode toggle on the home screen overrides it.
        .preferredColorScheme(model.settings.forcedScheme)
    }
}
