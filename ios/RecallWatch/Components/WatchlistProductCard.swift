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
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remove from watchlist")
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
        .accessibilityAddTraits(isExpanded ? [] : .isButton)
    }

  private func matchBadge(_ confidence: MatchConfidence) -> some View {
    let isStrong = confidence == .strong
    return HStack(spacing: SpacingTokens.xxs) {
      Image(systemName: isStrong ? "exclamationmark.triangle.fill" : "questionmark.circle.fill")
        .font(.caption)
        .foregroundStyle(isStrong ? ColorTokens.warning : ColorTokens.foregroundSecondary)
        .contentTransition(.symbolEffect(.replace))
      Text(isStrong ? "Likely recall match" : "Possible recall match")
        .font(.caption.weight(.semibold))
    }
    .padding(.horizontal, SpacingTokens.sm)
    .padding(.vertical, SpacingTokens.xxs)
    .background(isStrong ? ColorTokens.warning.opacity(0.15) : Color.yellow.opacity(0.2))
    .clipShape(Capsule())
  }
}