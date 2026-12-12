import SwiftUI

struct ErrorBannerView: View {
  let message: String
  var onDismiss: (() -> Void)?

  var body: some View {
    HStack(alignment: .top, spacing: SpacingTokens.sm) {
      Image(systemName: "exclamationmark.triangle.fill")
        .foregroundStyle(ColorTokens.danger)
        .accessibilityHidden(true)

      Text(message)
        .font(.subheadline)
        .foregroundStyle(.primary)
        .frame(maxWidth: .infinity, alignment: .leading)

      if let onDismiss {
        Button(action: onDismiss) {
          Image(systemName: "xmark.circle.fill")
            .foregroundStyle(ColorTokens.foregroundSecondary)
        }
        .buttonStyle(.plain)
        .frame(minWidth: SpacingTokens.minTouch, minHeight: SpacingTokens.minTouch)
        .accessibilityLabel(L10n.Action.dismissError)
      }
    }
    .padding(SpacingTokens.md)
    .background(ColorTokens.errorBanner)
    .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
    .accessibilityElement(children: .combine)
  }
}