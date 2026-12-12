import StoreKit
import SwiftUI

struct PaywallPlanCard: View {
    let product: Product
    let isSelected: Bool
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: SpacingTokens.md) {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text(product.displayName)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(product.description)
                        .font(.caption)
                        .foregroundStyle(ColorTokens.foregroundSecondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: SpacingTokens.xs)

                VStack(alignment: .trailing, spacing: 2) {
                    Text(product.displayPrice)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(ColorTokens.brandTeal)
                    if product.id.contains("yearly") {
                        Text(L10n.Paywall.bestValue)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(ColorTokens.accent)
                    }
                }

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? ColorTokens.brandTeal : ColorTokens.foregroundSecondary)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(SpacingTokens.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ColorTokens.backgroundSecondary)
            .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous)
                    .stroke(isSelected ? ColorTokens.brandTeal : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .redacted(reason: isLoading ? .placeholder : [])
        .accessibilityLabel("\(product.displayName), \(product.displayPrice)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}