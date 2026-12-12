import SwiftUI
import UIKit
import VisionKit

struct ScanView: View {
    @Binding var selectedTab: Int

    @Environment(WatchlistStore.self) private var watchlist
    @Environment(SubscriptionStore.self) private var subscription
    @Environment(RecallCheckService.self) private var recallCheck

    @State private var manualBarcode = ""
    @State private var isLoading = false
    @State private var feedback: ScanFeedback?
    @State private var showScanner = false
    @State private var showPaywall = false
    @State private var manualExpanded = false
    @State private var lookupBarcode: String?
    @State private var resolvedPreview: (name: String, brand: String)?

    private enum ScanFeedback: Equatable {
        case success(String)
        case error(String)

        var isSuccess: Bool {
            if case .success = self { return true }
            return false
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: SpacingTokens.lg) {
                        feedbackSection
                        lookupPreviewSection
                        scanHero
                            .opacity(secondaryDimmed ? 0.4 : 1)
                            .animation(MotionAccess.animation(MotionTokens.springSnappy) ?? .linear(duration: 0.01), value: isLoading)
                        manualSection
                            .opacity(secondaryDimmed ? 0.4 : 1)
                            .animation(MotionAccess.animation(MotionTokens.springSnappy) ?? .linear(duration: 0.01), value: isLoading)
                    }
                    .padding(.horizontal, SpacingTokens.screenHorizontal)
                    .padding(.top, SpacingTokens.md)
                    .padding(.bottom, 120)
                }

                if !isLoading {
                    VStack {
                        Spacer()
                        PrimaryActionButton(title: "Scan barcode", systemImage: "barcode.viewfinder") {
                            presentScanner()
                        }
                        .successPulseReceiver()
                        .padding(.horizontal, SpacingTokens.screenHorizontal)
                        .padding(.bottom, SpacingTokens.lg)
                    }
                }
            }
            .navigationTitle("Scan")
            .fullScreenCover(isPresented: $showScanner) {
                NavigationStack {
                    BarcodeScannerView { code in
                        showScanner = false
                        Task { await lookup(barcode: code) }
                    }
                    .ignoresSafeArea()
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close") { showScanner = false }
                        }
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .onAppear { watchlist.isPro = subscription.isPro }
            .onChange(of: subscription.isPro) { _, pro in watchlist.isPro = pro }
        }
    }

    private var secondaryDimmed: Bool {
        isLoading || lookupBarcode != nil
    }

    @ViewBuilder
    private var feedbackSection: some View {
        if let feedback {
            switch feedback {
            case .success(let message):
                successBanner(message)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            case .error(let message):
                ErrorBannerView(message: message) {
                    MotionAccess.withPreferred { self.feedback = nil }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    @ViewBuilder
    private var lookupPreviewSection: some View {
        if let barcode = lookupBarcode {
            ScanLookupPreview(
                barcode: barcode,
                productName: resolvedPreview?.name,
                brand: resolvedPreview?.brand,
                isRedacted: resolvedPreview == nil
            )
            .transition(.asymmetric(
                insertion: .scale(scale: 0.95).combined(with: .opacity),
                removal: .opacity
            ))
        }
    }

    private var scanHero: some View {
        VStack(spacing: SpacingTokens.md) {
            Image(systemName: heroSymbol)
                .font(.system(size: 56))
                .foregroundStyle(ColorTokens.brandTeal)
                .symbolRenderingMode(.hierarchical)
                .contentTransition(.symbolEffect(.replace))
                .frame(maxWidth: .infinity)
                .padding(.vertical, SpacingTokens.xl)
                .background(ColorTokens.brandTeal.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
                .accessibilityHidden(true)

            Text(heroTitle)
                .font(.title3.weight(.semibold))

            Text("Point your camera at a grocery UPC. We’ll add the product to your watchlist and check recalls.")
                .font(.subheadline)
                .foregroundStyle(ColorTokens.foregroundSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var heroSymbol: String {
        if isLoading { return "hourglass" }
        return "barcode.viewfinder"
    }

    private var heroTitle: String {
        isLoading ? "Looking up product…" : "Scan a pantry product"
    }

    private var manualSection: some View {
        DisclosureGroup(isExpanded: $manualExpanded) {
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                TextField("UPC", text: $manualBarcode)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .disabled(isLoading)

                Button("Look up product") {
                    Task {
                        await lookup(barcode: manualBarcode.trimmingCharacters(in: .whitespaces))
                    }
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .disabled(manualBarcode.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
            }
            .padding(.top, SpacingTokens.xs)
        } label: {
            Text("Enter code manually")
                .font(.subheadline.weight(.medium))
        }
        .tint(ColorTokens.foregroundSecondary)
    }

    private func successBanner(_ message: String) -> some View {
        HStack(spacing: SpacingTokens.sm) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(ColorTokens.success)
                .contentTransition(.symbolEffect(.replace))
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.primary)
            Spacer()
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.successBanner)
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
        .successPulseReceiver()
    }

    private func lookup(barcode: String) async {
        guard !barcode.isEmpty else { return }
        guard watchlist.canAddItem else {
            showPaywall = true
            return
        }

        MotionAccess.withPreferred {
            isLoading = true
            feedback = nil
            lookupBarcode = barcode
            resolvedPreview = nil
            manualExpanded = false
        }

        let started = ContinuousClock.now

        defer {
            Task { @MainActor in
                isLoading = false
                try? await Task.sleep(for: .milliseconds(600))
                if feedback?.isSuccess == true {
                    lookupBarcode = nil
                    resolvedPreview = nil
                }
            }
        }

        do {
            async let productTask = OpenFoodFactsAPI.fetchProduct(barcode: barcode)
            let product = try await productTask

            await ensureMinimumLookupDisplay(since: started)

            try watchlist.add(
                barcode: product.code ?? barcode,
                brand: product.displayBrand,
                productName: product.displayName
            )

            MotionAccess.withPreferred {
                resolvedPreview = (product.displayName, product.displayBrand)
                feedback = .success("Added \(product.displayName) to your watchlist.")
            }
            manualBarcode = ""
            SuccessPulse.fire()
            HapticFeedback.success()

            await recallCheck.refresh(watchlist: watchlist.items)
            if !recallCheck.matches.isEmpty {
                selectedTab = Theme.Tab.alerts
            }
        } catch WatchlistStore.WatchlistError.limitReached {
            lookupBarcode = nil
            showPaywall = true
        } catch {
            MotionAccess.withPreferred {
                lookupBarcode = nil
                feedback = .error(error.localizedDescription)
            }
            HapticFeedback.error()
        }
    }

    private func presentScanner() {
        guard DataScannerViewController.isSupported, DataScannerViewController.isAvailable else {
            MotionAccess.withPreferred {
                manualExpanded = true
                feedback = .error("Barcode scanning isn’t available here. Enter the UPC manually.")
            }
            HapticFeedback.warning()
            return
        }
        showScanner = true
    }

    private func ensureMinimumLookupDisplay(since start: ContinuousClock.Instant) async {
        let elapsed = start.duration(to: .now)
        let minimum: Duration = .milliseconds(280)
        if elapsed < minimum {
            let wait = minimum - elapsed
            try? await Task.sleep(for: wait)
        }
    }
}