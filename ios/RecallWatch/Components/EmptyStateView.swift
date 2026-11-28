import SwiftUI

struct EmptyStateView: View {
  let systemImage: String
  let title: String
  let message: String

  var body: some View {
    VStack(spacing: SpacingTokens.md) {
      Image(systemName: systemImage)
        .font(.system(size: 44))
        .foregroundStyle(ColorTokens.foregroundSecondary)
        .symbolRenderingMode(.hierarchical)
        .accessibilityHidden(true)

      Text(title)
        .font(.title3.weight(.semibold))
        .multilineTextAlignment(.center)

      Text(message)
        .font(.subheadline)
        .foregroundStyle(ColorTokens.foregroundSecondary)
        .multilineTextAlignment(.center)
    }
    .padding(SpacingTokens.lg)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .accessibilityElement(children: .combine)
  }
}