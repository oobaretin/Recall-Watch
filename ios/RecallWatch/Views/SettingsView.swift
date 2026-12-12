import SwiftUI
import UserNotifications

struct SettingsView: View {
    @Environment(SubscriptionStore.self) private var subscription
    @Environment(PushSyncService.self) private var pushSync
    @Environment(OnboardingStore.self) private var onboarding
    @Environment(HapticCoordinator.self) private var haptics
    @State private var showPaywall = false
    @State private var monitoringDetailsExpanded = false
    @State private var aboutExpanded = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: SpacingTokens.lg) {
                    if let err = pushSync.lastSyncError {
                        ErrorBannerView(message: err) {
                            pushSync.clearLastSyncError()
                        }
                    }

                    SettingsSectionCard(title: L10n.Settings.sectionAlerts, systemImage: "bell.badge") {
                        LabeledContent(L10n.Settings.notifications, value: label(for: pushSync.authorizationStatus))

                        DisclosureGroup(isExpanded: $monitoringDetailsExpanded) {
                            Text(monitoringFootnote)
                                .font(.footnote)
                                .foregroundStyle(ColorTokens.foregroundSecondary)
                                .padding(.top, SpacingTokens.xxs)
                        } label: {
                            Text(L10n.Settings.howMonitoring)
                                .font(.subheadline)
                        }
                        .tint(ColorTokens.brandTeal)

                        if pushSync.authorizationStatus == .denied || pushSync.authorizationStatus == .notDetermined {
                            Button(L10n.Action.enableNotifications) {
                                Task {
                                    onboarding.setNotificationPreference(.optedIn)
                                    await pushSync.activatePushAfterUserOptIn()
                                }
                            }
                            .font(.subheadline.weight(.medium))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .frame(minHeight: SpacingTokens.minTouch)
                        }
                    }

                    SettingsSectionCard(title: L10n.Settings.sectionAccount, systemImage: "person.crop.circle") {
                        LabeledContent(L10n.Settings.plan, value: subscription.isPro ? L10n.Settings.planPro : L10n.Settings.planFree)
                        if !subscription.isPro {
                            Button(L10n.Settings.seePro) {
                                showPaywall = true
                            }
                            .font(.subheadline)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }

                    DisclosureGroup(isExpanded: $aboutExpanded) {
                        Text(aboutCopy)
                            .font(.footnote)
                            .foregroundStyle(ColorTokens.foregroundSecondary)
                            .padding(.top, SpacingTokens.xs)
                        LegalLinksRow()
                            .padding(.top, SpacingTokens.xs)
                    } label: {
                        Text(L10n.Settings.about)
                            .font(.headline)
                    }
                    .padding(SpacingTokens.md)
                    .background(ColorTokens.backgroundSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))

                    #if DEBUG
                    DisclosureGroup("Developer tools") {
                        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                            LabeledContent("Worker", value: AppConfiguration.enableCloudChecks ? "Connected" : "Not configured")
                            LabeledContent("Push token", value: pushSync.pushTokenHex == nil ? "Pending" : "Registered")
                            Button(L10n.Settings.showOnboarding) {
                                onboarding.isComplete = false
                            }
                            .font(.footnote)
                        }
                        .padding(.top, SpacingTokens.xs)
                    }
                    .padding(SpacingTokens.md)
                    .background(ColorTokens.backgroundSecondary)
                    .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
                    #endif
                }
                .padding(.horizontal, SpacingTokens.screenHorizontal)
                .padding(.vertical, SpacingTokens.md)
                .padding(.bottom, SpacingTokens.xl)
            }
            .navigationTitle(L10n.Nav.settings)
            .safeAreaInset(edge: .bottom) {
                if !subscription.isPro {
                    PrimaryActionButton(title: L10n.Action.upgradePro) {
                        showPaywall = true
                    }
                    .padding(.horizontal, SpacingTokens.screenHorizontal)
                    .padding(.bottom, SpacingTokens.md)
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
                    .environment(haptics)
            }
        }
    }

    private var monitoringFootnote: String {
        if AppConfiguration.enableCloudChecks {
            return "Recall checks can use a cached openFDA feed. New matches may arrive as push notifications when enabled."
        }
        return "Turn on notifications to hear when recall checks find a match. Background server monitoring is off until cloud sync is configured."
    }

    private var aboutCopy: String {
        "Recall Watch compares your saved products against recent FDA food enforcement records and Open Food Facts metadata. Always verify recalls with official sources."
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