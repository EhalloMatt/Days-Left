import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appSettings: AppSettings

    var body: some View {
        ZStack {
            if appSettings.useLiquidGlass {
                // Built-in iOS blur effect (no wrapper needed)
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .ignoresSafeArea()
                    .transition(.opacity.combined(with: .scale))
            } else {
                Color(.systemBackground)
                    .ignoresSafeArea()
            }

            VStack(spacing: 24) {
                Text("Welcome to Days Left")
                    .font(.largeTitle)
                    .bold()

                Toggle("Enable Liquid Glass Theme", isOn: $appSettings.useLiquidGlass)
                    .padding()

                Button("Get Started") {
                    appSettings.hasSeenOnboarding = true
                }
                .padding()
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .padding()
        }
        .animation(.easeInOut(duration: 0.6), value: appSettings.useLiquidGlass)
    }
}
