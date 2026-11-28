import SwiftUI

enum MotionTokens {
  /// Doherty threshold — UI should feel responsive within ~400ms.
  static let fast: Double = 0.28
  static let standard: Double = 0.38

  static let springSnappy = Animation.spring(response: 0.35, dampingFraction: 0.82)
  static let springBouncy = Animation.spring(response: 0.45, dampingFraction: 0.68)
  static let springRubber = Animation.interpolatingSpring(stiffness: 220, damping: 18)

  /// Stagger between list items / phased reveals.
  static func staggerDelay(index: Int, step: Double = 0.05) -> Double {
    Double(index) * step
  }
}

enum MotionAccess {
  /// Returns instant animation when Reduce Motion is on.
  @MainActor
  static func animation(_ preferred: Animation = MotionTokens.springSnappy) -> Animation? {
    UIAccessibility.isReduceMotionEnabled ? nil : preferred
  }

  @MainActor
  static func withPreferred(_ preferred: Animation = MotionTokens.springSnappy, _ body: () -> Void) {
    if let animation = animation(preferred) {
      withAnimation(animation, body)
    } else {
      body()
    }
  }
}