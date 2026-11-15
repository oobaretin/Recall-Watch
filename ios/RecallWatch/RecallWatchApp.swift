import SwiftUI

@main
struct RecallWatchApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @State private var watchlist = WatchlistStore()
    @State private var subscription = SubscriptionStore()
    @State private var recallCheck = RecallCheckService()
    @State private var pushSync = PushSyncService()
    @State private var onboarding = OnboardingStore()
    @State private var selectedTab = 0

    var body: some Scene {
        WindowGroup {
            RootTabView(selection: $selectedTab)
                .environment(watchlist)
                .environment(subscription)
                .environment(recallCheck)
                .environment(pushSync)
                .environment(onboarding)
                .fullScreenCover(isPresented: showOnboarding) {
                    OnboardingView { enableNotifications, openScan in
                        finishOnboarding(enableNotifications: enableNotifications, openScan: openScan)
                    }
                }
                .task {
                    wireDependencies()
                    appDelegate.pushSync = pushSync
                    await pushSync.prepareSession()
                    if onboarding.isComplete {
                        await pushSync.enableRemoteNotifications()
                        await pushSync.syncWithWorker(
                            watchlist: watchlist.items,
                            isPro: subscription.isPro
                        )
                    }
                }
                .onChange(of: subscription.isPro) { _, isPro in
                    watchlist.isPro = isPro
                    Task {
                        await pushSync.syncWithWorker(watchlist: watchlist.items, isPro: isPro)
                    }
                }
                .onChange(of: pushSync.pushTokenHex) { _, _ in
                    Task {
                        await pushSync.syncWithWorker(watchlist: watchlist.items, isPro: subscription.isPro)
                    }
                }
        }
    }

    private var showOnboarding: Binding<Bool> {
        Binding(
            get: { !onboarding.isComplete },
            set: { presented in
                if !presented { onboarding.markComplete() }
            }
        )
    }

    private func finishOnboarding(enableNotifications: Bool, openScan: Bool) {
        onboarding.markComplete()
        if openScan {
            selectedTab = 1
        }
        Task {
            if enableNotifications {
                await pushSync.enableRemoteNotifications()
            }
            await pushSync.syncWithWorker(watchlist: watchlist.items, isPro: subscription.isPro)
        }
    }

    private func wireDependencies() {
        watchlist.onWatchlistChanged = { items in
            Task {
                await pushSync.syncWithWorker(watchlist: items, isPro: subscription.isPro)
            }
        }
    }
}