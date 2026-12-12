import SwiftUI

struct RootTabView: View {
    @Binding var selection: Int
    @Environment(RecallCheckService.self) private var recallCheck
    @Environment(HapticCoordinator.self) private var haptics

    var body: some View {
        TabView(selection: $selection) {
            Tab(L10n.Tab.scan, systemImage: "barcode.viewfinder", value: Theme.Tab.scan) {
                ScanView(selectedTab: $selection)
            }

            Tab(L10n.Tab.watchlist, systemImage: "list.bullet.rectangle", value: Theme.Tab.watchlist) {
                WatchlistView(selectedTab: $selection)
            }

            Tab(L10n.Tab.alerts, systemImage: "bell.badge", value: Theme.Tab.alerts) {
                AlertsView(selectedTab: $selection)
            }
            .badge(min(recallCheck.matches.count, 99))

            Tab(L10n.Tab.settings, systemImage: "gearshape", value: Theme.Tab.settings) {
                SettingsView()
            }
        }
        .environment(haptics)
    }
}