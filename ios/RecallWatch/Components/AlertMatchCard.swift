import RecallWatchCore
import SwiftUI

struct AlertMatchCard: View {
    let match: RecallMatch
    let watchlistItem: WatchlistItem?

    private var isStrong: Bool { match.confidence == .strong }

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            HStack(alignment: .top) {
                severityBadge
                Spacer(minLength: SpacingTokens.xs)
            }

            Text(match.recall.productDescription ?? "Product")
                .font(.headline)
                .multilineTextAlignment(.leading)

            Text(match.recall.recallingFirm ?? "Unknown firm")
                .font(.subheadline)
                .foregroundStyle(ColorTokens.foregroundSecondary)

            if let item = watchlistItem {
                Text(L10n.Card.onYourList(item.productName))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            HStack {
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        .padding(SpacingTokens.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ColorTokens.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous)
                .stroke(isStrong ? ColorTokens.warning.opacity(0.35) : ColorTokens.warning.opacity(0.2), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityHint(L10n.Card.opensRecall)
    }

    private var severityBadge: some View {
        HStack(spacing: SpacingTokens.xxs) {
            Image(systemName: isStrong ? "exclamationmark.triangle.fill" : "questionmark.circle.fill")
                .font(.caption)
                .foregroundStyle(isStrong ? ColorTokens.warning : ColorTokens.foregroundSecondary)
                .contentTransition(.symbolEffect(.replace))
                .accessibilityHidden(true)

            Text(isStrong ? L10n.Card.likelyShort : L10n.Card.possibleShort)
                .font(.caption.weight(.bold))
        }
        .padding(.horizontal, SpacingTokens.sm)
        .padding(.vertical, SpacingTokens.xxs)
        .background(isStrong ? ColorTokens.warning.opacity(0.18) : ColorTokens.warning.opacity(0.12))
        .clipShape(Capsule())
        .accessibilityLabel(isStrong ? L10n.Card.likelyMatch : L10n.Card.possibleMatch)
    }
}