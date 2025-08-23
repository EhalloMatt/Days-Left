import SwiftUI
import EventKit
import LocalAuthentication
import Foundation
import Combine

class AppSettings: ObservableObject {
    // ✅ Onboarding
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding: Bool = false
    
    // ✅ Themes
    @AppStorage("darkModeEnabled") var darkModeEnabled: Bool = false
    @AppStorage("useLiquidGlass") var useLiquidGlass: Bool = false
    
    // ✅ Notifications toggle (future use)
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    
    // ✅ Face ID / biometric unlock
    @Published var isUnlocked: Bool = false
    
    // ✅ Calendar / EventKit
    @Published var eventStore: EKEventStore? = nil
    @Published var calendarAccessGranted: Bool = false
    
    // ✅ Manual events
    @Published var manualDates: [ManualDate] = []
    
    // MARK: - Functions
    
    func addManualDate(title: String, date: Date) {
        let newEvent = ManualDate(id: UUID(), title: title, date: date)
        manualDates.append(newEvent)
    }
    
    func removeManualDate(id: UUID) {
        manualDates.removeAll { $0.id == id }
    }
    
    func authenticateWithBiometrics() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                                   localizedReason: "Unlock to access your events") { success, _ in
                DispatchQueue.main.async {
                    self.isUnlocked = success
                }
            }
        } else if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthentication,
                                   localizedReason: "Unlock to access your events") { success, _ in
                DispatchQueue.main.async {
                    self.isUnlocked = success
                }
            }
        } else {
            DispatchQueue.main.async {
                self.isUnlocked = false
            }
        }
    }
    
    func requestCalendarAccess() {
        let store = EKEventStore()
        self.eventStore = store
        
        if #available(iOS 17, *) {
            store.requestFullAccessToEvents { granted, _ in
                DispatchQueue.main.async {
                    self.calendarAccessGranted = granted
                    if granted {
                        self.eventStore = store
                    }
                }
            }
        } else {
            store.requestAccess(to: .event) { granted, _ in
                DispatchQueue.main.async {
                    self.calendarAccessGranted = granted
                    if granted {
                        self.eventStore = store
                    }
                }
            }
        }
    }
    
    func resetOnboarding() {
        hasSeenOnboarding = false
    }
}

// MARK: - Manual Event Model
struct ManualDate: Identifiable, Codable {
    let id: UUID
    var title: String
    var date: Date
}
