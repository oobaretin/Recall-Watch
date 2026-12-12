import SwiftUI

/// Single primary CTA — full width, thumb-friendly, min 44pt.
struct PrimaryActionButton: View {
  @Environment(HapticCoordinator.self) private var haptics

  let title: String
  var systemImage: String?
  var isLoading: Bool = false
  let action: () -> Void

  var body: some View {
    Button(action: handleTap) {
      HStack(spacing: SpacingTokens.xs) {
        if isLoading {
          ProgressView()
            .tint(.white)
        } else if let systemImage {
          Image(systemName: systemImage)
            .contentTransition(.symbolEffect(.replace))
        }
        Text(title)
          .font(.headline)
      }
      .frame(maxWidth: .infinity)
      .frame(minHeight: SpacingTokens.minTouch)
      .padding(.horizontal, SpacingTokens.md)
    }
    .buttonStyle(.borderedProminent)
    .tint(ColorTokens.accent)
    .disabled(isLoading)
    .accessibilityValue(isLoading ? "Loading" : "")
  }

  private func handleTap() {
    haptics.lightImpact()
    action()
  }
}