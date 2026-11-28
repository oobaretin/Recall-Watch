import RecallWatchCore
import SwiftUI

/// Expanded watchlist item — morphs from `WatchlistProductCard` via shared namespace.
struct WatchlistItemDetailView: View {
    let item: WatchlistItem
    let matches: [RecallMatch]
    let namespace: Namespace.ID
    let onClose: () -> Void
    let onDelete: () -> Void
    let onOpenMatch: (RecallMatch) -> Void

    @State private var confirmDelete = false

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: SpacingTokens.lg) {
                    if matches.isEmpty {
                        Text("No FDA matches yet for this item. Run a recall check from your watchlist.")
                            .font(.subheadline)
                            .foregroundStyle(ColorTokens.foregroundSecondary)
                    } else {
                        Text("Recall matches")
                            .font(.headline)

                        ForEach(matches, id: \.recall.id) { match in
                            Button {
                                HapticFeedback.lightImpact()
                                onOpenMatch(match)
                            } label: {
                                matchRow(match)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    disclaimer
                }
                .padding(SpacingTokens.md)
            }
        }
        .background(ColorTokens.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
        .matchedGeometryEffect(id: "card-\(item.id)", in: namespace, isSource: true)
        .shadow(color: .black.opacity(0.12), radius: 24, y: 12)
        .confirmationDialog(
            "Remove \(item.productName)?",
            isPresented: $confirmDelete,
            titleVisibility: .visible
        ) {
            Button("Remove from watchlist", role: .destructive) {
                HapticFeedback.warning()
                onDelete()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
            HStack {
                Button(action: {
                    MotionAccess.withPreferred { onClose() }
                }) {
                    Image(systemName: "chevron.down.circle.fill")
                        .font(.title3)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(ColorTokens.brandTeal)
                        .frame(minWidth: SpacingTokens.minTouch, minHeight: SpacingTokens.minTouch)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close")

                Spacer()

                Button("Remove") {
                    confirmDelete = true
                }
                .font(.footnote)
                .foregroundStyle(ColorTokens.danger)
                .frame(minHeight: SpacingTokens.minTouch)
                .accessibilityLabel("Remove from watchlist")
            }

            Text(item.productName)
                .font(.title2.weight(.semibold))
                .matchedGeometryEffect(id: "title-\(item.id)", in: namespace)

            Text(item.brand)
                .font(.subheadline)
                .foregroundStyle(ColorTokens.foregroundSecondary)
                .matchedGeometryEffect(id: "brand-\(item.id)", in: namespace)

            if let code = item.barcode {
                Text("UPC \(code)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(SpacingTokens.md)
    }

    private func matchRow(_ match: RecallMatch) -> some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
            Text(match.confidence == .strong ? "Likely match" : "Possible match")
                .font(.caption.weight(.bold))
                .foregroundStyle(match.confidence == .strong ? ColorTokens.warning : ColorTokens.foregroundSecondary)

            Text(match.recall.productDescription ?? "Product")
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.leading)

            Text(match.recall.recallingFirm ?? "Unknown firm")
                .font(.caption)
                .foregroundStyle(ColorTokens.foregroundSecondary)

            HStack {
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(SpacingTokens.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ColorTokens.background)
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.buttonRadius, style: .continuous))
    }

    private var disclaimer: some View {
        Text("Matches are heuristic. Confirm with the manufacturer and FDA before discarding products.")
            .font(.footnote)
            .foregroundStyle(ColorTokens.foregroundSecondary)
    }
}
