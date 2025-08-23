import Foundation
import EventKit

final class EventStoreManager: ObservableObject {
    enum AuthState {
        case unknown, denied, restricted, authorizedReadWrite, authorizedWriteOnly
    }

    @Published var authorization: AuthState = .unknown
    @Published var calendars: [EKCalendar] = []

    private let store = EKEventStore()

    init() {
        refreshAuthStatus()
    }

    func requestAccess() {
        if #available(iOS 17.0, *) {
            // iOS 17 and later: request full access
            store.requestFullAccessToEvents { [weak self] granted, _ in
                DispatchQueue.main.async {
                    self?.authorization = granted ? .authorizedReadWrite : .denied
                    if granted { self?.loadCalendars() }
                }
            }
        } else {
            // iOS 16 and earlier
            store.requestAccess(to: .event) { [weak self] granted, _ in
                DispatchQueue.main.async {
                    self?.authorization = granted ? .authorizedReadWrite : .denied
                    if granted { self?.loadCalendars() }
                }
            }
        }
    }

    func refreshAuthStatus() {
        let status = EKEventStore.authorizationStatus(for: .event)

        if #available(iOS 17.0, *) {
            switch status {
            case .fullAccess:
                authorization = .authorizedReadWrite
                loadCalendars()
            case .writeOnly:
                authorization = .authorizedWriteOnly
            case .denied:
                authorization = .denied
            case .restricted:
                authorization = .restricted
            case .notDetermined:
                authorization = .unknown
            @unknown default:
                authorization = .unknown
            }
        } else {
            switch status {
            case .authorized:
                authorization = .authorizedReadWrite
                loadCalendars()
            case .denied:
                authorization = .denied
            case .restricted:
                authorization = .restricted
            case .notDetermined:
                authorization = .unknown
            // 👇 Must include these even though they never occur pre-iOS 17,
            // otherwise the compiler complains about exhaustiveness
            case .fullAccess:
                authorization = .authorizedReadWrite
                loadCalendars()
            case .writeOnly:
                authorization = .authorizedWriteOnly
            @unknown default:
                authorization = .unknown
            }
        }
    }

    private func loadCalendars() {
        calendars = store.calendars(for: .event)
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    func calendar(with identifier: String?) -> EKCalendar? {
        guard let id = identifier else { return nil }
        return calendars.first { $0.calendarIdentifier == id }
    }

    func upcomingEvents(in calendar: EKCalendar, from start: Date = .now, daysAhead: Int = 365) -> [EKEvent] {
        let end = Calendar.current.date(byAdding: .day, value: daysAhead, to: start) ?? start
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: [calendar])
        return store.events(matching: predicate).sorted { $0.startDate < $1.startDate }
    }

    func nextEvent(in calendar: EKCalendar, from date: Date = .now) -> EKEvent? {
        upcomingEvents(in: calendar, from: date).first { $0.startDate > date }
    }

    func detectedEndOfSchoolDate(in calendar: EKCalendar, from date: Date = .now) -> Date? {
        let events = upcomingEvents(in: calendar, from: date, daysAhead: 400)
        let keywords = [
            "last day of school",
            "end of school",
            "school ends",
            "final day",
            "graduation",
            "semester ends",
            "term ends"
        ].map { $0.lowercased() }

        let matching = events.filter { ev in
            let title = (ev.title ?? "").lowercased()
            return keywords.contains { title.contains($0) }
        }

        if let keywordMatch = matching.sorted(by: { $0.startDate < $1.startDate }).last {
            return keywordMatch.endDate ?? keywordMatch.startDate
        }

        // fallback: last May–July event
        let cal = Calendar.current
        let mayToJuly = events.filter {
            let m = cal.component(.month, from: $0.startDate)
            return (5...7).contains(m)
        }
        return mayToJuly.last?.endDate ?? mayToJuly.last?.startDate
    }
}
