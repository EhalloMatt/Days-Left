import SwiftUI
import EventKit

struct CalendarPickerView: View {
    @ObservedObject var eventStore: EventStoreManager
    @Binding var selectedCalendarIdentifier: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Choose your school calendar").font(.headline)

            if eventStore.calendars.isEmpty {
                Text("No calendars found. Add your school’s subscribed calendar in Settings → Calendar → Accounts.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                Picker("School Calendar", selection: $selectedCalendarIdentifier) {
                    Text("None").tag(String?.none)
                    ForEach(eventStore.calendars, id: \.calendarIdentifier) { cal in
                        Text(cal.title).tag(String?(cal.calendarIdentifier))
                    }
                }
                .pickerStyle(.menu)
            }
        }
    }
}
