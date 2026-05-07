import Foundation
import LocalAuthentication

@Observable
final class AppLockService {
    var isLocked = true
    var isAppLockEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "enableAppLock") }
        set {
            UserDefaults.standard.set(newValue, forKey: "enableAppLock")
            if !newValue {
                isLocked = false
            }
        }
    }

    var biometricType: LABiometryType {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return .none
        }
        return context.biometryType
    }

    var biometricName: String {
        switch biometricType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        default: return "Passcode"
        }
    }

    func authenticate() {
        guard isAppLockEnabled else {
            isLocked = false
            return
        }

        let context = LAContext()
        context.localizedCancelTitle = "Enter Passcode"
        context.localizedFallbackTitle = "Enter Passcode"

        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock VoxDiary") { success, _ in
                DispatchQueue.main.async {
                    self.isLocked = !success
                }
            }
        } else {
            isLocked = false
        }
    }

    func lockApp() {
        if isAppLockEnabled {
            isLocked = true
        }
    }
}
