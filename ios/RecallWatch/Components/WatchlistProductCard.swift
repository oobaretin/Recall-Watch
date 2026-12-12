import RecallWatchCore
import SwiftUI

struct WatchlistProductCard: View {
    let item: WatchlistItem
    var primaryMatch: RecallMatch?
    var isExpanded: Bool
    let namespace: Namespace.ID
    var onDelete: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text(item.productName)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .matchedGeometryEffect(id: "title-\(item.id)", in: namespace)

                    Text(item.brand)
                        .font(.subheadline)
                        .foregroundStyle(ColorTokens.foregroundSecondary)
                        .matchedGeometryEffect(id: "brand-\(item.id)", in: namespace)
                }

                Spacer(minLength: SpacingTokens.sm)

                if let onDelete, !isExpanded {
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.footnote)
                            .foregroundStyle(ColorTokens.danger)
                            .frame(minWidth: SpacingTokens.minTouch, minHeight: SpacingTokens.minTouch)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n.Action.removeFromWatchlist)
                }
            }

            if let code = item.barcode {
                Text("UPC \(code)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            if let primaryMatch {
                matchBadge(primaryMatch.confidence)
            }
        }
        .padding(SpacingTokens.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ColorTokens.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
        .matchedGeometryEffect(id: "card-\(item.id)", in: namespace, isSource: !isExpanded)
        .contentShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

  private func matchBadge(_ confidence: MatchConfidence) -> some View {
    let isStrong = confidence == .strong
    return HStack(spacing: SpacingTokens.xxs) {
      Image(systemName: isStrong ? "exclamationmark.triangle.fill" : "questionmark.circle.fill")
        .font(.caption)
        .foregroundStyle(isStrong ? ColorTokens.warning : ColorTokens.foregroundSecondary)
        .contentTransition(.symbolEffect(.replace))
      Text(isStrong ? L10n.Card.likelyMatch : L10n.Card.possibleMatch)
        .font(.caption.weight(.semibold))
    }
    .padding(.horizontal, SpacingTokens.sm)
    .padding(.vertical, SpacingTokens.xxs)
    .background(isStrong ? ColorTokens.warning.opacity(0.15) : ColorTokens.warning.opacity(0.12))
    .clipShape(Capsule())
  }
}