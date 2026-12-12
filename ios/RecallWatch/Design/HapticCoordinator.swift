import Observation
import SwiftUI

/// Drives `sensoryFeedback` from imperative UI actions (iOS 17+).
@Observable @MainActor
final class HapticCoordinator {
    private(set) var trigger: UInt = 0
    private(set) var pending: SensoryFeedback = .success

    func fire(_ feedback: SensoryFeedback) {
        pending = feedback
        trigger &+= 1
    }

    func success() { fire(.success) }
    func warning() { fire(.warning) }
    func error() { fire(.error) }
    func lightImpact() { fire(.impact(weight: .light)) }
    func selectionChanged() { fire(.selection) }
}