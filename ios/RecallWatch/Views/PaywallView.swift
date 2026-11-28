import StoreKit
import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(SubscriptionStore.self) private var subscription
    @Environment(WatchlistStore.self) private var watchlist

    @State private var isPurchasing = false
    @State private var purchaseError: String?
    @State private var selectedProductID: String?

    private let benefits: [(String, String)] = [
        ("infinity", "Unlimited watchlist items"),
        ("bell.badge", "Ongoing recall checks"),
        ("doc.text", "Full recall detail screens"),
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: SpacingTokens.lg) {
                        hero
                        benefitsBlock
                        plansBlock
                        legalFootnote
                        LegalLinksRow()

                        Button("Restore purchases") {
                            Task { await restore() }
                        }
                        .font(.footnote)
                        .foregroundStyle(ColorTokens.foregroundSecondary)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: SpacingTokens.minTouch)
                    }
                    .padding(.horizontal, SpacingTokens.screenHorizontal)
                    .padding(.vertical, SpacingTokens.md)
                    .padding(.bottom, 100)
                }

                VStack {
                    Spacer()
                    if let product = selectedProduct {
                        PrimaryActionButton(
                            title: isPurchasing ? "Processing…" : "Continue with \(product.displayName)",
                            isLoading: isPurchasing
                        ) {
                            purchase(product)
                        }
                        .successPulseReceiver()
                        .disabled(isPurchasing)
                        .padding(.horizontal, SpacingTokens.screenHorizontal)
                        .padding(.bottom, SpacingTokens.md)
                    }
                }
            }
            .navigationTitle("Recall Watch Pro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        HapticFeedback.selectionChanged()
                        dismiss()
                    }
                }
            }
            .task {
                await subscription.loadProducts()
                pickDefaultSelection()
            }
            .onChange(of: subscription.products.count) { _, _ in
                if selectedProductID == nil {
                    pickDefaultSelection()
                }
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            Image(systemName: "star.circle.fill")
                .font(.system(size: 44))
                .foregroundStyle(ColorTokens.accent)
                .symbolRenderingMode(.hierarchical)
            Text("Go Pro")
                .font(.title.bold())
            Text("Unlock unlimited items and keep recall monitoring on your whole pantry.")
                .font(.subheadline)
                .foregroundStyle(ColorTokens.foregroundSecondary)
        }
        .padding(SpacingTokens.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [ColorTokens.brandTeal.opacity(0.15), ColorTokens.brandNavy.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
    }

    private var benefitsBlock: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            Text("Included")
                .font(.headline)

            ForEach(benefits, id: \.1) { icon, title in
                Label(title, systemImage: icon)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
            }
        }
        .padding(SpacingTokens.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ColorTokens.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
    }

    @ViewBuilder
    private var plansBlock: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            Text("Choose a plan")
                .font(.headline)

            if let message = purchaseError {
                ErrorBannerView(message: message) {
                    purchaseError = nil
                }
            }

            if subscription.products.isEmpty {
                if subscription.isLoadingProducts {
                    ForEach(0 ..< 2, id: \.self) { _ in
                        LoadingRow()
                            .padding(SpacingTokens.sm)
                            .background(ColorTokens.backgroundSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
                    }
                } else {
                    EmptyStateView(
                        systemImage: "creditcard.trianglebadge.exclamationmark",
                        title: "Plans unavailable",
                        message: subscription.lastLoadError
                            ?? "We couldn’t load subscriptions. Check your connection and try again."
                    )
                    .frame(minHeight: 160)

                    Button("Try again") {
                        Task { await subscription.loadProducts() }
                    }
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .center)
                }
            } else {
                ForEach(subscription.products, id: \.id) { product in
                    PaywallPlanCard(
                        product: product,
                        isSelected: selectedProductID == product.id,
                        isLoading: false
                    ) {
                        HapticFeedback.selectionChanged()
                        MotionAccess.withPreferred {
                            selectedProductID = product.id
                        }
                    }
                }
            }

            if let loadErr = subscription.lastLoadError, !subscription.products.isEmpty {
                Text(loadErr)
                    .font(.caption)
                    .foregroundStyle(ColorTokens.warning)
            }
        }
    }

    private var legalFootnote: some View {
        Text("Payment is charged to your Apple ID. Subscriptions renew automatically unless canceled in Settings at least 24 hours before the period ends.")
            .font(.caption2)
            .foregroundStyle(ColorTokens.foregroundSecondary)
    }

    private var selectedProduct: Product? {
        if let selectedProductID,
           let match = subscription.products.first(where: { $0.id == selectedProductID }) {
            return match
        }
        return subscription.products.first
    }

    private func pickDefaultSelection() {
        guard selectedProductID == nil else { return }
        if let yearly = subscription.products.first(where: { $0.id.contains("yearly") }) {
            selectedProductID = yearly.id
        } else {
            selectedProductID = subscription.products.first?.id
        }
    }

    private func purchase(_ product: Product) {
        isPurchasing = true
        purchaseError = nil
        Task {
            defer { isPurchasing = false }
            do {
                try await subscription.purchase(product)
                watchlist.isPro = subscription.isPro
                if subscription.isPro {
                    SuccessPulse.fire()
                    HapticFeedback.success()
                    dismiss()
                }
            } catch {
                purchaseError = error.localizedDescription
                HapticFeedback.error()
            }
        }
    }

    private func restore() async {
        await subscription.restore()
        watchlist.isPro = subscription.isPro
        if subscription.isPro {
            SuccessPulse.fire()
            HapticFeedback.success()
            dismiss()
        } else {
            HapticFeedback.warning()
        }
    }
}