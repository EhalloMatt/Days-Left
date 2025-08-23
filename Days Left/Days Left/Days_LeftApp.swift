import SwiftUI

@main
struct Days_LeftApp: App {
    @StateObject private var appSettings = AppSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appSettings) // ✅ injects AppSettings globally
        }
    }
}
