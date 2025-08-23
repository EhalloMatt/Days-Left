import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appSettings: AppSettings
    
    var body: some View {
        ZStack {
            if appSettings.useLiquidGlass {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea()
                    .transition(.opacity.combined(with: .scale))
            } else {
                Color(.systemBackground)
                    .ignoresSafeArea()
            }

            TabView {
                CountdownPage()
                    .tabItem { Label("Countdowns", systemImage: "calendar") }

                ManualDatesPage()
                    .tabItem { Label("Manual Dates", systemImage: "plus") }

                SettingsPage()
                    .tabItem { Label("Settings", systemImage: "gear") }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: appSettings.useLiquidGlass)
        .preferredColorScheme(appSettings.darkModeEnabled ? .dark : .light)
    }
}
