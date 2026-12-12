import RecallWatchCore
import SwiftUI

struct AlertsView: View {
    @Binding var selectedTab: Int

    @Environment(WatchlistStore.self) private var watchlist
    @Environment(RecallCheckService.self) private var recallCheck

    @State private var revealedKeys: Set<String> = []

    var body: some View {
        NavigationStack {
            ZStack {
                mainContent
                    .opacity(recallCheck.isLoading && recallCheck.matches.isEmpty ? 0.5 : 1)

                if recallCheck.isLoading, recallCheck.matches.isEmpty {
                    loadingOverlay
                }
            }
            .navigationTitle("Alerts")
            .navigationDestination(for: RecallMatch.self) { match in
                RecallDetailView(match: match, item: item(for: match))
            }
            .toolbar {
                if let last = recallCheck.lastChecked, !recallCheck.matches.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text("Checked \(last, style: .relative)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if shouldShowPrimaryCTA {
                    PrimaryActionButton(
                        title: primaryCTATitle,
                        systemImage: primaryCTAIcon,
                        isLoading: recallCheck.isLoading
                    ) {
                        Task { await checkRecalls() }
                    }
                    .disabled(recallCheck.isLoading)
                    .padding(.horizontal, SpacingTokens.screenHorizontal)
                    .padding(.bottom, SpacingTokens.md)
                }
            }
            .refreshable {
                await checkRecalls()
            }
        }
    }

    private var shouldShowPrimaryCTA: Bool {
        !watchlist.items.isEmpty || recallCheck.matches.isEmpty
    }

    private var primaryCTATitle: String {
        if watchlist.items.isEmpty {
            return "Scan a product"
        }
        return recallCheck.isLoading ? "Checking…" : "Check for recalls"
    }

    private var primaryCTAIcon: String? {
        watchlist.items.isEmpty ? "barcode.viewfinder" : "arrow.clockwise"
    }

    @ViewBuilder
    private var mainContent: some View {
        VStack(spacing: 0) {
            if let error = recallCheck.errorMessage {
                ErrorBannerView(message: error) {
                    recallCheck.clearError()
                }
                .padding(SpacingTokens.md)
            }

            if recallCheck.matches.isEmpty {
                EmptyStateView(
                    systemImage: "checkmark.shield",
                    title: "No recall matches",
                    message: emptyDescriptionText
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: SpacingTokens.sm) {
                        ForEach(Array(recallCheck.matches.enumerated()), id: \.element) { index, match in
                            let key = matchKey(match)
                            HStack(alignment: .top, spacing: SpacingTokens.xs) {
                                NavigationLink(value: match) {
                                    AlertMatchCard(
                                        match: match,
                                        watchlistItem: item(for: match)
                                    )
                                }
                                .buttonStyle(.plain)

                                Button {
                                    HapticFeedback.warning()
                                    MotionAccess.withPreferred {
                                        recallCheck.dismissMatch(match)
                                    }
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(ColorTokens.foregroundSecondary)
                                        .frame(minWidth: SpacingTokens.minTouch, minHeight: SpacingTokens.minTouch)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Dismiss alert")
                            }
                            .opacity(revealedKeys.contains(key) ? 1 : 0)
                            .offset(y: revealedKeys.contains(key) ? 0 : 14)
                            .mask { revealMask(isVisible: revealedKeys.contains(key)) }
                            .onAppear {
                                revealRow(key: key, index: index)
                            }
                        }
                    }
                    .padding(.horizontal, SpacingTokens.screenHorizontal)
                    .padding(.vertical, SpacingTokens.md)
                    .padding(.bottom, SpacingTokens.xl)
                }
            }
        }
    }

    private var loadingOverlay: some View {
        VStack {
            Spacer()
            ScrollView {
                LazyVStack(spacing: SpacingTokens.sm) {
                    ForEach(0 ..< 3, id: \.self) { _ in
                        LoadingRow()
                    }
                }
                .padding(.horizontal, SpacingTokens.screenHorizontal)
            }
            .allowsHitTesting(false)
            Spacer()
        }
    }

    private func revealMask(isVisible: Bool) -> some View {
        RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous)
            .scale(
                x: isVisible ? 1 : 0.9,
                y: isVisible ? 1 : 0.55,
                anchor: .top
            )
    }

    private func revealRow(key: String, index: Int) {
        guard !revealedKeys.contains(key) else { return }
        let delay = MotionTokens.staggerDelay(index: index)
        if UIAccessibility.isReduceMotionEnabled {
            revealedKeys.insert(key)
        } else {
            withAnimation(MotionTokens.springSnappy.delay(delay)) {
                revealedKeys.insert(key)
            }
        }
    }

    private func matchKey(_ match: RecallMatch) -> String {
        "\(match.watchlistItemID.uuidString)-\(match.recall.id)"
    }

    private var emptyDescriptionText: String {
        if watchlist.items.isEmpty {
            return "Add products from the Scan tab, then we’ll compare them to recent FDA enforcement data."
        }
        return "Tap below to compare your watchlist to recent FDA enforcement data."
    }

    private func item(for match: RecallMatch) -> WatchlistItem? {
        watchlist.items.first { $0.id == match.watchlistItemID }
    }

    private func checkRecalls() async {
        if watchlist.items.isEmpty {
            selectedTab = Theme.Tab.scan
            HapticFeedback.selectionChanged()
            return
        }
        await recallCheck.refresh(watchlist: watchlist.items)
        if !recallCheck.matches.isEmpty {
            HapticFeedback.warning()
        } else if recallCheck.errorMessage == nil {
            HapticFeedback.success()
        }
    }
}