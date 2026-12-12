import SwiftUI

/// Placeholder product card shown during Open Food Facts lookup (redacted / resolved).
struct ScanLookupPreview: View {
    let barcode: String
    var productName: String?
    var brand: String?
    var isRedacted: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            Label(L10n.Lookup.lookingUp, systemImage: "sparkle.magnifyingglass")
                .font(.caption.weight(.semibold))
                .foregroundStyle(ColorTokens.brandTeal)
                .contentTransition(.symbolEffect(.replace))

            Text(productName ?? "Product name")
                .font(.title3.weight(.semibold))

            Text(brand ?? "Brand")
                .font(.subheadline)
                .foregroundStyle(ColorTokens.foregroundSecondary)

            Text(barcode)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(SpacingTokens.md)
        .background(ColorTokens.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
        .redacted(reason: isRedacted ? .placeholder : [])
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isRedacted ? "Looking up product" : "Product \(productName ?? "")")
    }
}