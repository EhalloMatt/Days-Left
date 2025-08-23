import SwiftUI
import EventKit

struct CountdownPage: View {
    @EnvironmentObject var settings: AppSettings
    @State private var events: [EKEvent] = []
    private let eventStore = EKEventStore()
    
    var body: some View {
        NavigationStack {
            if events.isEmpty {
                VStack {
                    Spacer()
                    Text("No upcoming events")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Text("Add events in Calendar to see them here.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Spacer()
                }
                .navigationTitle("Countdowns")
            } else {
                List(events, id: \.eventIdentifier) { event in
                    VStack(alignment: .leading) {
                        Text(event.title)
                            .font(.headline)
                        if let countdown = countdownString(for: event.startDate) {
                            Text(countdown)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .navigationTitle("Countdowns")
            }
        }
        .onAppear(perform: requestAccess)
    }
    
    private func requestAccess() {
        if #available(iOS 17.0, *) {
            eventStore.requestFullAccessToEvents { granted, error in
                if granted {
                    loadEvents()
                }
            }
        } else {
            eventStore.requestAccess(to: .event) { granted, error in
                if granted {
                    loadEvents()
                }
            }
        }
    }
    
    private func loadEvents() {
        let calendars = eventStore.calendars(for: .event)
        let oneYearFromNow = Date().addingTimeInterval(60*60*24*365)
        let predicate = eventStore.predicateForEvents(withStart: Date(), end: oneYearFromNow, calendars: calendars)
        let fetchedEvents = eventStore.events(matching: predicate)
        DispatchQueue.main.async {
            self.events = fetchedEvents
        }
    }
    
    private func daysUntil(_ date: Date) -> Int? {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.startOfDay(for: date)
        let components = calendar.dateComponents([.day], from: start, to: end)
        return components.day
    }
    
    private func countdownString(for date: Date) -> String? {
        let now = Date()
        if date <= now {
            return nil
        }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day, .hour, .minute], from: now, to: date)
        let dayPart = components.day ?? 0
        let hourPart = components.hour ?? 0
        let minutePart = components.minute ?? 0
        
        var parts: [String] = []
        if dayPart > 0 {
            parts.append("\(dayPart) day" + (dayPart > 1 ? "s" : ""))
        }
        if hourPart > 0 {
            parts.append("\(hourPart) hour" + (hourPart > 1 ? "s" : ""))
        }
        if minutePart > 0 && dayPart == 0 { // Show minutes only if less than a day left
            parts.append("\(minutePart) minute" + (minutePart > 1 ? "s" : ""))
        }
        
        return parts.joined(separator: ", ") + " left"
    }
}
