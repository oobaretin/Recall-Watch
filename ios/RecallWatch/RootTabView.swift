import SwiftUI

struct RootTabView: View {
    @Binding var selection: Int

    var body: some View {
        TabView(selection: $selection) {
            WatchlistView()
                .tabItem { Label("Watchlist", systemImage: "list.bullet.rectangle") }
                .tag(0)

            ScanView()
                .tabItem { Label("Scan", systemImage: "barcode.viewfinder") }
                .tag(1)

            AlertsView()
                .tabItem { Label("Alerts", systemImage: "bell.badge") }
                .tag(2)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
                .tag(3)
        }
    }
}