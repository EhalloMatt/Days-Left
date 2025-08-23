import SwiftUI

struct ManualEvent: View {
    @EnvironmentObject var appSettings: AppSettings
    @State private var eventName: String = ""
    @State private var eventDate: Date = Date()

    var body: some View {
        Form {
            Section(header: Text("Add Manual Event")) {
                TextField("Event name", text: $eventName)
                
                DatePicker(
                    "Event date",
                    selection: $eventDate,
                    displayedComponents: .date
                )
                
                Button(action: {
                    // FIX: match AppSettings function signature
                    appSettings.addManualDate(title: eventName, date: eventDate)
                    
                    eventName = ""
                    eventDate = Date()
                }) {
                    Text("Save Event")
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .disabled(eventName.isEmpty)
            }
        }
        .navigationTitle("Manual Event")
    }
}

#Preview {
    ManualEvent()
        .environmentObject(AppSettings())
}
