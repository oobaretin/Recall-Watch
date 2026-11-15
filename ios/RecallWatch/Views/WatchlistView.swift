import SwiftUI
import RecallWatchCore

struct WatchlistView: View {
    @Environment(WatchlistStore.self) private var watchlist
    @Environment(SubscriptionStore.self) private var subscription
    @Environment(RecallCheckService.self) private var recallCheck

    var body: some View {
        NavigationStack {
            Group {
                if watchlist.items.isEmpty {
                    ContentUnavailableView(
                        "Nothing on your watchlist",
                        systemImage: "cart",
                        description: Text("Scan a barcode to add pantry items.")
                    )
                } else {
                    List {
                        if !watchlist.isPro {
                            Text("\(watchlist.items.count)/\(WatchlistStore.freeItemLimit) items (Free)")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        ForEach(watchlist.items) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.productName).font(.headline)
                                Text(item.brand).font(.subheadline).foregroundStyle(.secondary)
                                if let code = item.barcode {
                                    Text("UPC \(code)").font(.caption).foregroundStyle(.tertiary)
                                }
                            }
                        }
                        .onDelete { offsets in
                            watchlist.remove(at: offsets)
                        }
                    }
                }
            }
            .navigationTitle("Watchlist")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            watchlist.isPro = subscription.isPro
                            await recallCheck.refresh(watchlist: watchlist.items)
                        }
                    } label: {
                        if recallCheck.isLoading {
                            ProgressView()
                        } else {
                            Label("Check recalls", systemImage: "arrow.clockwise")
                        }
                    }
                    .disabled(watchlist.items.isEmpty || recallCheck.isLoading)
                }
            }
            .onAppear {
                watchlist.isPro = subscription.isPro
            }
            .onChange(of: subscription.isPro) { _, pro in
                watchlist.isPro = pro
            }
        }
    }
}