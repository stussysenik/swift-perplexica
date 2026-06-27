import SwiftUI

/// App entry point. The demo runs entirely on in-memory mock clients, so it works
/// offline and in previews; the live wiring swaps in at `AppDependencies` without
/// any view change.
@main
struct PerplexicaApp: App {
    var body: some Scene {
        WindowGroup {
            RootView(dependencies: .demo)
        }
        #if os(macOS)
        .defaultSize(width: 1180, height: 800)
        #endif
    }
}
