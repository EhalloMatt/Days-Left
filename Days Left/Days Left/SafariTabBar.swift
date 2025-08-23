import SwiftUI

struct SafariTabBar: View {
    enum Tab {
        case countdown
        case manualDates
    }
    
    @Binding var selectedTab: Tab
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CountdownView()
                .tabItem {
                    Label("Countdown", systemImage: "clock")
                }
                .tag(Tab.countdown)
            ManualDatesView()
                .tabItem {
                    Label("Manual Dates", systemImage: "calendar")
                }
                .tag(Tab.manualDates)
        }
    }
}

struct CountdownView: View {
    var body: some View {
        Text("Countdown View")
    }
}

struct ManualDatesView: View {
    var body: some View {
        Text("Manual Dates View")
    }
}
