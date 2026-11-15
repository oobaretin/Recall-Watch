import SwiftUI

struct ScanView: View {
    @Environment(WatchlistStore.self) private var watchlist
    @Environment(SubscriptionStore.self) private var subscription

    @State private var manualBarcode = ""
    @State private var isLoading = false
    @State private var message: String?
    @State private var showScanner = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button {
                        showScanner = true
                    } label: {
                        Label("Scan barcode", systemImage: "barcode.viewfinder")
                    }

                    TextField("Or enter UPC", text: $manualBarcode)
                        .keyboardType(.numberPad)
                    Button("Look up product") {
                        Task { await lookup(barcode: manualBarcode.trimmingCharacters(in: .whitespaces)) }
                    }
                    .disabled(manualBarcode.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
                }

                if isLoading {
                    HStack {
                        Spacer()
                        ProgressView("Looking up product…")
                        Spacer()
                    }
                }

                if let message {
                    Section {
                        Text(message)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Scan")
            .sheet(isPresented: $showScanner) {
                BarcodeScannerView { code in
                    showScanner = false
                    Task { await lookup(barcode: code) }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .onAppear { watchlist.isPro = subscription.isPro }
            .onChange(of: subscription.isPro) { _, pro in watchlist.isPro = pro }
        }
    }

    private func lookup(barcode: String) async {
        guard !barcode.isEmpty else { return }
        guard watchlist.canAddItem else {
            showPaywall = true
            return
        }

        isLoading = true
        message = nil
        defer { isLoading = false }

        do {
            let product = try await OpenFoodFactsAPI.fetchProduct(barcode: barcode)
            try watchlist.add(
                barcode: product.code ?? barcode,
                brand: product.displayBrand,
                productName: product.displayName
            )
            message = "Added \(product.displayName)."
            manualBarcode = ""
        } catch WatchlistStore.WatchlistError.limitReached {
            showPaywall = true
        } catch {
            message = error.localizedDescription
        }
    }
}