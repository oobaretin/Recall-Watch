import Foundation
import Observation

@Observable
final class OnboardingStore {
    private static let completionKey = "com.recallwatch.onboarding.complete"

    var isComplete: Bool {
        didSet {
            UserDefaults.standard.set(isComplete, forKey: Self.completionKey)
        }
    }

    init() {
        isComplete = UserDefaults.standard.bool(forKey: Self.completionKey)
    }

    func markComplete() {
        isComplete = true
    }

    #if DEBUG
    func resetForPreviews() {
        UserDefaults.standard.removeObject(forKey: Self.completionKey)
        isComplete = false
    }
    #endif
}