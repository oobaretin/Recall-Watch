import UIKit

/// Central haptics for success / warning / selection.
enum HapticFeedback {
  private static let impactLight = UIImpactFeedbackGenerator(style: .light)
  private static let impactMedium = UIImpactFeedbackGenerator(style: .medium)
  private static let notification = UINotificationFeedbackGenerator()
  private static let selection = UISelectionFeedbackGenerator()

  static func prepare() {
    impactLight.prepare()
    impactMedium.prepare()
    notification.prepare()
    selection.prepare()
  }

  static func success() {
    notification.notificationOccurred(.success)
  }

  static func warning() {
    notification.notificationOccurred(.warning)
  }

  static func error() {
    notification.notificationOccurred(.error)
  }

  static func lightImpact() {
    impactLight.impactOccurred()
  }

  static func selectionChanged() {
    selection.selectionChanged()
  }
}