import SwiftUI
import UserNotifications

struct SettingsView: View {
    @Environment(SubscriptionStore.self) private var subscription
    @Environment(PushSyncService.self) private var pushSync
    @Environment(OnboardingStore.self) private var onboarding
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            List {
                Section("Cloud alerts") {
                    LabeledContent("Worker", value: AppConfiguration.enableCloudChecks ? "Connected" : "Not configured")
                    LabeledContent("Push token", value: pushSync.pushTokenHex == nil ? "Pending" : "Registered")
                    LabeledContent("Notifications", value: label(for: pushSync.authorizationStatus))
                    if let err = pushSync.lastSyncError {
                        Text(err).font(.footnote).foregroundStyle(.red)
                    }
                    Text("When the Worker is configured, recall checks use a cached openFDA feed. Cron pushes alerts for strong matches (all users) and possible matches (Pro).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Account") {
                    LabeledContent("Plan", value: subscription.isPro ? "Pro" : "Free")
                    if !subscription.isPro {
                        Button("Upgrade to Pro") { showPaywall = true }
                    }
                }

                Section("About") {
                    Text("Recall Watch compares your saved products against recent FDA food enforcement records and Open Food Facts metadata. Always verify recalls with official sources.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                #if DEBUG
                Section("Developer") {
                    Button("Show onboarding again") {
                        onboarding.isComplete = false
                    }
                }
                #endif
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private func label(for status: UNAuthorizationStatus) -> String {
        switch status {
        case .authorized, .provisional, .ephemeral: return "Allowed"
        case .denied: return "Denied"
        case .notDetermined: return "Not asked"
        @unknown default: return "Unknown"
        }
    }
}