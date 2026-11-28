import Foundation
import Observation

@Observable
final class OnboardingStore {
    private static let completionKey = "com.recallwatch.onboarding.complete"
    private static let notificationPreferenceKey = "com.recallwatch.onboarding.notifications"

    enum NotificationPreference: String {
        case undetermined
        case optedIn
        case declined
    }

    var isComplete: Bool {
        didSet {
            UserDefaults.standard.set(isComplete, forKey: Self.completionKey)
        }
    }

    var notificationPreference: NotificationPreference {
        didSet {
            UserDefaults.standard.set(notificationPreference.rawValue, forKey: Self.notificationPreferenceKey)
        }
    }

    var userOptedInToPush: Bool {
        notificationPreference == .optedIn
    }

    init() {
        isComplete = UserDefaults.standard.bool(forKey: Self.completionKey)
        if let raw = UserDefaults.standard.string(forKey: Self.notificationPreferenceKey),
           let pref = NotificationPreference(rawValue: raw) {
            notificationPreference = pref
        } else {
            notificationPreference = .undetermined
        }
    }

    func markComplete() {
        isComplete = true
    }

    func setNotificationPreference(_ preference: NotificationPreference) {
        notificationPreference = preference
    }

    #if DEBUG
    func resetForPreviews() {
        UserDefaults.standard.removeObject(forKey: Self.completionKey)
        UserDefaults.standard.removeObject(forKey: Self.notificationPreferenceKey)
        isComplete = false
        notificationPreference = .undetermined
    }
    #endif
}