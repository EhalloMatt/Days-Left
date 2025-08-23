import SwiftUI

struct SettingsPage: View {
    @EnvironmentObject var appSettings: AppSettings

    var body: some View {
        NavigationView {
            Form {
                Toggle("Dark Mode", isOn: $appSettings.darkModeEnabled)
                Toggle("Liquid Glass Theme", isOn: $appSettings.useLiquidGlass)
            }
            .navigationTitle("Settings")
        }
    }
}
