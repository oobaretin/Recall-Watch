import SwiftUI
import RecallWatchCore

struct AlertsView: View {
    @Environment(WatchlistStore.self) private var watchlist
    @Environment(RecallCheckService.self) private var recallCheck

    var body: some View {
        NavigationStack {
            Group {
                if recallCheck.matches.isEmpty {
                    ContentUnavailableView(
                        "No recall matches",
                        systemImage: "checkmark.shield",
                        description: Text("Run a recall check from the Watchlist tab after adding products.")
                    )
                } else {
                    List(recallCheck.matches, id: \.recall.id) { match in
                        NavigationLink {
                            RecallDetailView(match: match, item: item(for: match))
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(confidenceTitle(match.confidence))
                                        .font(.caption.bold())
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .background(match.confidence == .strong ? Color.orange.opacity(0.2) : Color.yellow.opacity(0.25))
                                        .clipShape(Capsule())
                                    Spacer()
                                }
                                Text(match.recall.productDescription ?? "Product")
                                    .font(.headline)
                                Text(match.recall.recallingFirm ?? "Unknown firm")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .swipeActions {
                            Button("Dismiss", role: .destructive) {
                                recallCheck.dismissMatch(match)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Alerts")
            .toolbar {
                if let last = recallCheck.lastChecked {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text(last, style: .relative)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .refreshable {
                await recallCheck.refresh(watchlist: watchlist.items)
            }
            if let error = recallCheck.errorMessage {
                Text(error).font(.footnote).foregroundStyle(.red).padding()
            }
        }
    }

    private func item(for match: RecallMatch) -> WatchlistItem? {
        watchlist.items.first { $0.id == match.watchlistItemID }
    }

    private func confidenceTitle(_ confidence: MatchConfidence) -> String {
        confidence == .strong ? "Likely match" : "Possible match"
    }
}