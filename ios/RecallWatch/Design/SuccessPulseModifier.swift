import SwiftUI

/// Brief scale + glow on success; disabled when Reduce Motion is on.
struct SuccessPulseModifier: ViewModifier {
  @Environment(HapticCoordinator.self) private var haptics
  @State private var pulsing = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  func body(content: Content) -> some View {
    content
      .scaleEffect(pulsing && !reduceMotion ? 1.04 : 1.0)
      .shadow(
        color: ColorTokens.accent.opacity(pulsing && !reduceMotion ? 0.35 : 0),
        radius: pulsing ? 12 : 0
      )
      .onChange(of: pulsing) { _, isOn in
        guard isOn, !reduceMotion else { return }
        Task { @MainActor in
          try? await Task.sleep(for: .milliseconds(320))
          pulsing = false
        }
      }
      .onReceive(NotificationCenter.default.publisher(for: .recallWatchSuccessPulse)) { _ in
        if reduceMotion {
          haptics.success()
        } else {
          pulsing = true
          haptics.success()
        }
      }
  }
}

extension View {
  func successPulseReceiver() -> some View {
    modifier(SuccessPulseModifier())
  }
}

enum SuccessPulse {
  static func fire() {
    NotificationCenter.default.post(name: .recallWatchSuccessPulse, object: nil)
  }
}

extension Notification.Name {
  static let recallWatchSuccessPulse = Notification.Name("recallWatch.successPulse")
}