import SwiftData
import SwiftUI

@main
struct RecallWatchApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    let sharedModelContainer: ModelContainer

    @State private var watchlist: WatchlistStore
    @State private var subscription = SubscriptionStore()
    @State private var recallCheck = RecallCheckService()
    @State private var pushSync = PushSyncService()
    @State private var onboarding = OnboardingStore()
    @State private var isOnboardingPresented = false
    @State private var haptics = HapticCoordinator()
    @State private var selectedTab = Theme.Tab.scan

    init() {
        let container = Self.makeModelContainer()
        sharedModelContainer = container
        _watchlist = State(
            initialValue: WatchlistStore(modelContext: container.mainContext)
        )
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(selection: $selectedTab)
                .environment(watchlist)
                .environment(subscription)
                .environment(recallCheck)
                .environment(pushSync)
                .environment(onboarding)
                .environment(haptics)
                .tint(Theme.accent)
                .sensoryFeedback(haptics.pending, trigger: haptics.trigger)
                .fullScreenCover(isPresented: $isOnboardingPresented) {
                    OnboardingView { enableNotifications, openScan, declinedNotifications in
                        finishOnboarding(
                            enableNotifications: enableNotifications,
                            openScan: openScan,
                            declinedNotifications: declinedNotifications
                        )
                    }
                    .environment(haptics)
                }
                .onAppear {
                    isOnboardingPresented = !onboarding.isComplete
                }
                .onChange(of: onboarding.isComplete) { _, complete in
                    if !complete { isOnboardingPresented = true }
                }
                .task {
                    wireDependencies()
                    appDelegate.pushSync = pushSync
                    await pushSync.prepareSession()
                    if onboarding.isComplete {
                        if onboarding.userOptedInToPush {
                            await pushSync.registerWithAPNsIfAllowed()
                        }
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
        .modelContainer(sharedModelContainer)
    }

    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([WatchlistEntity.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Recall Watch SwiftData failed to load: \(error.localizedDescription)")
        }
    }

    private func finishOnboarding(
        enableNotifications: Bool,
        openScan: Bool,
        declinedNotifications: Bool
    ) {
        isOnboardingPresented = false
        onboarding.markComplete()
        if enableNotifications {
            onboarding.setNotificationPreference(.optedIn)
        } else if declinedNotifications {
            onboarding.setNotificationPreference(.declined)
        }
        if openScan {
            selectedTab = Theme.Tab.scan
        }
        Task {
            if enableNotifications {
                await pushSync.activatePushAfterUserOptIn()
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