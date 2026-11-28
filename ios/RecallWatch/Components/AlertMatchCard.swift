import RecallWatchCore
import SwiftUI

struct AlertMatchCard: View {
    let match: RecallMatch
    let watchlistItem: WatchlistItem?
    let onDismiss: () -> Void

    private var isStrong: Bool { match.confidence == .strong }

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            HStack(alignment: .top) {
                severityBadge

                Spacer(minLength: SpacingTokens.xs)

                Button(action: {
                    HapticFeedback.warning()
                    onDismiss()
                }) {
                    Image(systemName: "xmark")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(ColorTokens.foregroundSecondary)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss alert")
            }

            Text(match.recall.productDescription ?? "Product")
                .font(.headline)
                .multilineTextAlignment(.leading)

            Text(match.recall.recallingFirm ?? "Unknown firm")
                .font(.subheadline)
                .foregroundStyle(ColorTokens.foregroundSecondary)

            if let item = watchlistItem {
                Text("On your list: \(item.productName)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            HStack {
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(SpacingTokens.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ColorTokens.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous)
                .stroke(isStrong ? ColorTokens.warning.opacity(0.35) : Color.yellow.opacity(0.35), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }

    private var severityBadge: some View {
        HStack(spacing: SpacingTokens.xxs) {
            Image(systemName: isStrong ? "exclamationmark.triangle.fill" : "questionmark.circle.fill")
                .font(.caption)
                .foregroundStyle(isStrong ? ColorTokens.warning : ColorTokens.foregroundSecondary)
                .contentTransition(.symbolEffect(.replace))
                .accessibilityHidden(true)

            Text(isStrong ? "Likely match" : "Possible match")
                .font(.caption.weight(.bold))
        }
        .padding(.horizontal, SpacingTokens.sm)
        .padding(.vertical, SpacingTokens.xxs)
        .background(isStrong ? ColorTokens.warning.opacity(0.18) : Color.yellow.opacity(0.22))
        .clipShape(Capsule())
        .accessibilityLabel(isStrong ? "Likely recall match" : "Possible recall match")
    }
}