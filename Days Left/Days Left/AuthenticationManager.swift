//
//  AuthenticationManager.swift
//  Days Left
//
//  Created by Matthew Freedman on 8/22/25.
//



import LocalAuthentication

class AuthenticationManager {
    static let shared = AuthenticationManager()
    
    private init() {}
    
    /// Attempts biometric authentication (Face ID / Touch ID).
    /// - Parameter completion: Called with `true` on success, `false` on failure or unavailable.
    func authenticate(completion: @escaping (Bool) -> Void) {
        let context = LAContext()
        var error: NSError?
        
        // Check if biometric authentication is available
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Authenticate to access Days Left"
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, _ in
                DispatchQueue.main.async {
                    completion(success)
                }
            }
        } else {
            // Biometric authentication not available
            DispatchQueue.main.async {
                completion(false)
            }
        }
    }
}
