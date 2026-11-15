import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(SubscriptionStore.self) private var subscription
    @Environment(WatchlistStore.self) private var watchlist

    @State private var isPurchasing = false
    @State private var error: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Pro unlocks unlimited watchlist items and supports ongoing recall monitoring.")
                }

                Section("Included") {
                    Label("Unlimited watchlist items", systemImage: "infinity")
                    Label("On-demand + pull-to-refresh checks", systemImage: "bell.badge")
                    Label("Export-ready recall details", systemImage: "doc.text")
                }

                Section("Plans") {
                    if subscription.products.isEmpty {
                        Text("Subscriptions load from App Store Connect product IDs.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(subscription.products, id: \.id) { product in
                            Button {
                                purchase(product)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(product.displayName)
                                        Text(product.description).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(product.displayPrice)
                                }
                            }
                            .disabled(isPurchasing)
                        }
                    }
                }

                Section {
                    Button("Restore purchases") {
                        Task {
                            await subscription.restore()
                            watchlist.isPro = subscription.isPro
                            if subscription.isPro { dismiss() }
                        }
                    }
                }

                if let error {
                    Text(error).foregroundStyle(.red).font(.footnote)
                }
            }
            .navigationTitle("Recall Watch Pro")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func purchase(_ product: Product) {
        isPurchasing = true
        Task {
            defer { isPurchasing = false }
            do {
                try await subscription.purchase(product)
                watchlist.isPro = subscription.isPro
                if subscription.isPro { dismiss() }
            } catch {
                self.error = error.localizedDescription
            }
        }
    }
}