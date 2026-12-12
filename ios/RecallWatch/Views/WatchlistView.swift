import RecallWatchCore
import SwiftUI

struct WatchlistView: View {
    @Binding var selectedTab: Int

    @Environment(WatchlistStore.self) private var watchlist
    @Environment(SubscriptionStore.self) private var subscription
    @Environment(RecallCheckService.self) private var recallCheck

    @Namespace private var watchlistNamespace
    @State private var expandedItemID: UUID?
    @State private var revealedIDs: Set<UUID> = []
    @State private var pendingDeleteID: UUID?
    @State private var showDeleteConfirmation = false
    @State private var openMatch: RecallMatch?

    private var expandedItem: WatchlistItem? {
        guard let expandedItemID else { return nil }
        return watchlist.items.first { $0.id == expandedItemID }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                mainContent
                    .allowsHitTesting(expandedItemID == nil)
                    .opacity(expandedItemID == nil ? 1 : 0.35)

                if let item = expandedItem {
                    WatchlistItemDetailView(
                        item: item,
                        matches: matches(for: item),
                        namespace: watchlistNamespace,
                        onClose: collapseExpanded,
                        onDelete: {
                            let id = item.id
                            collapseExpanded()
                            watchlist.remove(id: id)
                        },
                        onOpenMatch: { match in
                            openMatch = match
                        }
                    )
                    .padding(.horizontal, SpacingTokens.screenHorizontal)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .zIndex(1)
                }
            }
            .animation(MotionAccess.animation(MotionTokens.springSnappy) ?? .linear(duration: 0.01), value: expandedItemID)
            .navigationTitle("Watchlist")
            .navigationDestination(item: $openMatch) { match in
                RecallDetailView(
                    match: match,
                    item: watchlist.items.first { $0.id == match.watchlistItemID }
                )
            }
            .overlay(alignment: .top) {
                if let error = watchlist.persistenceError {
                    ErrorBannerView(message: error) {
                        watchlist.clearPersistenceError()
                    }
                    .padding(SpacingTokens.md)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await checkRecalls() }
                    } label: {
                        if recallCheck.isLoading {
                            ProgressView()
                        } else {
                            Label("Check recalls", systemImage: "arrow.clockwise")
                        }
                    }
                    .disabled(watchlist.items.isEmpty || recallCheck.isLoading || expandedItemID != nil)
                    .accessibilityLabel("Check recalls")
                }
                if let last = recallCheck.lastChecked, !watchlist.items.isEmpty, expandedItemID == nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Text("Checked \(last, style: .relative)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if expandedItemID == nil, !watchlist.items.isEmpty {
                    PrimaryActionButton(
                        title: recallCheck.isLoading ? "Checking…" : "Check all recalls",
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
            .onAppear {
                watchlist.isPro = subscription.isPro
            }
            .onChange(of: subscription.isPro) { _, pro in
                watchlist.isPro = pro
            }
            .confirmationDialog(
                "Remove this item?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Remove", role: .destructive) {
                    if let id = pendingDeleteID {
                        watchlist.remove(id: id)
                        HapticFeedback.warning()
                    }
                    pendingDeleteID = nil
                }
                Button("Cancel", role: .cancel) {
                    pendingDeleteID = nil
                }
            }
            .onChange(of: showDeleteConfirmation) { _, isPresented in
                if !isPresented { pendingDeleteID = nil }
            }
        }
    }

    @ViewBuilder
    private var mainContent: some View {
        Group {
            if watchlist.isLoading {
                ScrollView {
                    LazyVStack(spacing: SpacingTokens.sm) {
                        ForEach(0 ..< 4, id: \.self) { _ in
                            LoadingRow()
                        }
                    }
                    .padding(SpacingTokens.screenHorizontal)
                }
            } else if watchlist.items.isEmpty {
                EmptyStateView(
                    systemImage: "cart",
                    title: "Nothing on your watchlist",
                    message: "Scan a barcode to add pantry items and check FDA recalls."
                )
                .safeAreaInset(edge: .bottom) {
                    PrimaryActionButton(title: "Scan your first product") {
                        selectedTab = Theme.Tab.scan
                    }
                    .padding(.horizontal, SpacingTokens.screenHorizontal)
                    .padding(.bottom, SpacingTokens.lg)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: SpacingTokens.sm) {
                        if !watchlist.isPro {
                            Text("\(watchlist.items.count)/\(WatchlistStore.freeItemLimit) items (Free)")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        ForEach(Array(watchlist.items.enumerated()), id: \.element.id) { index, item in
                            if expandedItemID != item.id {
                                Button {
                                    MotionAccess.withPreferred {
                                        HapticFeedback.selectionChanged()
                                        expandedItemID = item.id
                                    }
                                } label: {
                                    WatchlistProductCard(
                                        item: item,
                                        primaryMatch: primaryMatch(for: item),
                                        isExpanded: false,
                                        namespace: watchlistNamespace,
                                        onDelete: nil
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityHint("Expands product details")
                                .overlay(alignment: .topTrailing) {
                                    Button {
                                        pendingDeleteID = item.id
                                        showDeleteConfirmation = true
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.footnote)
                                            .foregroundStyle(ColorTokens.danger)
                                            .frame(minWidth: SpacingTokens.minTouch, minHeight: SpacingTokens.minTouch)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Remove from watchlist")
                                    .padding(.trailing, SpacingTokens.xxs)
                                }
                                .opacity(revealedIDs.contains(item.id) ? 1 : 0)
                                .offset(y: revealedIDs.contains(item.id) ? 0 : 12)
                                .mask { revealMask(for: item.id) }
                                .onAppear {
                                    revealCard(id: item.id, index: index)
                                }
                            } else {
                                Color.clear
                                    .frame(height: 120)
                            }
                        }
                    }
                    .padding(SpacingTokens.screenHorizontal)
                    .padding(.top, SpacingTokens.xs)
                    .padding(.bottom, SpacingTokens.xl)
                }
            }
        }
    }

    private func revealMask(for id: UUID) -> some View {
        RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous)
            .scale(
                x: revealedIDs.contains(id) ? 1 : 0.92,
                y: revealedIDs.contains(id) ? 1 : 0.6,
                anchor: .top
            )
    }

    private func revealCard(id: UUID, index: Int) {
        guard !revealedIDs.contains(id) else { return }
        let delay = MotionTokens.staggerDelay(index: index)
        if UIAccessibility.isReduceMotionEnabled {
            revealedIDs.insert(id)
        } else {
            withAnimation(MotionTokens.springSnappy.delay(delay)) {
                revealedIDs.insert(id)
            }
        }
    }

    private func collapseExpanded() {
        MotionAccess.withPreferred {
            expandedItemID = nil
        }
    }

    private func checkRecalls() async {
        watchlist.isPro = subscription.isPro
        await recallCheck.refresh(watchlist: watchlist.items)
    }

    private func matches(for item: WatchlistItem) -> [RecallMatch] {
        recallCheck.matches.filter { $0.watchlistItemID == item.id }
    }

    private func primaryMatch(for item: WatchlistItem) -> RecallMatch? {
        let all = matches(for: item)
        return all.first { $0.confidence == .strong } ?? all.first
    }
}