import SwiftUI

struct ManualDatesPage: View {
    @EnvironmentObject var appSettings: AppSettings
    @State private var newTitle: String = ""
    @State private var newDate: Date = Date()

    var body: some View {
        NavigationView {
            VStack {
                // ✅ Add New Manual Date
                Form {
                    Section(header: Text("Add Manual Date")) {
                        TextField("Event Title", text: $newTitle)
                        DatePicker("Date", selection: $newDate, displayedComponents: .date)

                        Button(action: {
                            guard !newTitle.isEmpty else { return }
                            appSettings.addManualDate(title: newTitle, date: newDate)
                            newTitle = ""
                            newDate = Date()
                        }) {
                            Label("Add Event", systemImage: "plus.circle.fill")
                                .foregroundColor(.blue)
                        }
                    }
                }
                .frame(height: 200)

                // ✅ List of Saved Manual Dates
                List {
                    ForEach(appSettings.manualDates) { event in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(event.title)
                                    .font(.headline)
                                Text(event.date, style: .date)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let id = appSettings.manualDates[index].id
                            appSettings.removeManualDate(id: id)
                        }
                    }
                }
            }
            .navigationTitle("Manual Dates")
        }
    }
}
