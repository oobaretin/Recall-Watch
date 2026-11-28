import SwiftUI

struct RootTabView: View {
    @Binding var selection: Int
    @Environment(RecallCheckService.self) private var recallCheck

    private var alertBadge: String? {
        let count = recallCheck.matches.count
        guard count > 0 else { return nil }
        return count > 99 ? "99+" : "\(count)"
    }

    var body: some View {
        TabView(selection: $selection) {
            ScanView(selectedTab: $selection)
                .tabItem { Label("Scan", systemImage: "barcode.viewfinder") }
                .tag(Theme.Tab.scan)

            WatchlistView(selectedTab: $selection)
                .tabItem { Label("Watchlist", systemImage: "list.bullet.rectangle") }
                .tag(Theme.Tab.watchlist)

            AlertsView(selectedTab: $selection)
                .tabItem { Label("Alerts", systemImage: "bell.badge") }
                .tag(Theme.Tab.alerts)
                .badge(alertBadge)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
                .tag(Theme.Tab.settings)
        }
    }
}