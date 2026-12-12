import SwiftUI

struct OnboardingView: View {
    var onFinish: (_ enableNotifications: Bool, _ openScanTab: Bool, _ declinedNotifications: Bool) -> Void

    @State private var page = 0
    @State private var revealedHowItWorksRows = 0
    @State private var welcomeVisible = false

    private let pageCount = 4

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(HapticCoordinator.self) private var haptics
    @ScaledMetric(relativeTo: .largeTitle) private var brandLogoSize: CGFloat = 140

    private var cloudMonitoringEnabled: Bool {
        AppConfiguration.enableCloudChecks
    }

    var body: some View {
        ZStack {
            ColorTokens.brandGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    if page < pageCount - 1 {
                        Button(L10n.Action.skip) {
                            haptics.selectionChanged()
                            onFinish(false, true, false)
                        }
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(minHeight: SpacingTokens.minTouch)
                        .padding(.horizontal, SpacingTokens.screenHorizontal)
                    }
                }
                .padding(.top, SpacingTokens.xs)

                TabView(selection: $page) {
                    welcomePage.tag(0)
                    howItWorksPage.tag(1)
                    trustPage.tag(2)
                    notificationsPage.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .frame(maxHeight: .infinity)
                .onChange(of: page) { _, newValue in
                    if newValue == 1 {
                        revealHowItWorksSteps()
                    }
                }

                footer
            }
        }
        .onAppear {
            if reduceMotion {
                welcomeVisible = true
            } else {
                withAnimation(MotionTokens.springSnappy.delay(0.05)) {
                    welcomeVisible = true
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: SpacingTokens.sm) {
            PrimaryActionButton(title: primaryTitle, action: primaryAction)
                .successPulseReceiver()

            if page == pageCount - 1 {
                Button(L10n.Action.notNow) {
                    haptics.selectionChanged()
                    onFinish(false, true, true)
                }
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.85))
                .frame(minHeight: 32)
            }
        }
        .padding(.horizontal, SpacingTokens.screenHorizontal)
        .padding(.bottom, SpacingTokens.xl)
    }

    private var primaryTitle: String {
        switch page {
        case 0: return L10n.Action.getStarted
        case 1, 2: return L10n.Action.continue
        case 3: return L10n.Action.turnOnAlerts
        default: return L10n.Action.continue
        }
    }

    private func primaryAction() {
        if page < pageCount - 1 {
            MotionAccess.withPreferred { page += 1 }
            haptics.selectionChanged()
        } else {
            SuccessPulse.fire()
            onFinish(true, true, false)
        }
    }

    private var welcomePage: some View {
        VStack(spacing: SpacingTokens.lg) {
            Spacer()
            Image("BrandLogo")
                .resizable()
                .scaledToFit()
                .frame(width: brandLogoSize, height: brandLogoSize)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                .opacity(welcomeVisible ? 1 : 0)
                .scaleEffect(welcomeVisible ? 1 : 0.92)
                .mask(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .scale(welcomeVisible ? 1 : 0.7, anchor: .center)
                )

            Text(L10n.Onboarding.appName)
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
                .opacity(welcomeVisible ? 1 : 0)
                .offset(y: welcomeVisible ? 0 : 8)

            Text(L10n.Onboarding.welcome)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.9))
                .padding(.horizontal, SpacingTokens.xl)
                .opacity(welcomeVisible ? 1 : 0)
            Spacer()
        }
    }

    private var howItWorksPage: some View {
        let steps: [(String, String, String)] = [
            ("barcode.viewfinder", L10n.Onboarding.stepScan, L10n.Onboarding.stepScanDetail),
            ("list.bullet.rectangle", L10n.Onboarding.stepWatchlist, L10n.Onboarding.stepWatchlistDetail),
            ("bell.badge", L10n.Onboarding.stepAlerts, L10n.Onboarding.stepAlertsDetail),
        ]

        return VStack(alignment: .leading, spacing: SpacingTokens.lg) {
            Spacer()
            Text(L10n.Onboarding.howItWorks)
                .font(.title.bold())
                .foregroundStyle(.white)

            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                onboardingRow(icon: step.0, title: step.1, detail: step.2)
                    .opacity(revealedHowItWorksRows > index ? 1 : 0)
                    .offset(x: revealedHowItWorksRows > index ? 0 : -12)
                    .mask(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .scale(x: revealedHowItWorksRows > index ? 1 : 0.85, anchor: .leading)
                    )
            }

            Spacer()
        }
        .padding(.horizontal, SpacingTokens.lg)
        .onAppear {
            if page == 1 { revealHowItWorksSteps() }
        }
    }

    private var trustPage: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            Spacer()
            Text(L10n.Onboarding.goodToKnow)
                .font(.title.bold())
                .foregroundStyle(.white)
            Text(L10n.Onboarding.disclaimer)
                .font(.body)
                .foregroundStyle(.white.opacity(0.92))
            Label(L10n.Onboarding.freePlan, systemImage: "checkmark.circle.fill")
            Label(L10n.Onboarding.proPlan, systemImage: "star.circle.fill")
            Spacer()
        }
        .padding(.horizontal, SpacingTokens.lg)
        .foregroundStyle(.white)
    }

    private var notificationsPage: some View {
        VStack(spacing: SpacingTokens.lg) {
            Spacer()
            ScaledSymbolImage(systemName: "bell.badge.fill", baseSize: 56)
                .foregroundStyle(ColorTokens.accent)
                .symbolEffect(.bounce, value: page)
                .accessibilityHidden(true)
            Text(L10n.Onboarding.stayAhead)
                .font(.title.bold())
                .foregroundStyle(.white)
            Text(notificationsBodyCopy)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.9))
                .padding(.horizontal, SpacingTokens.lg)
            Spacer()
        }
    }

    private var notificationsBodyCopy: String {
        if cloudMonitoringEnabled {
            return L10n.Onboarding.notifyCloud
        }
        return L10n.Onboarding.notifyLocal
    }

    private func onboardingRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: SpacingTokens.sm) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(ColorTokens.accent)
                .frame(width: 32)
                .contentTransition(.symbolEffect(.replace))
            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }

    private func revealHowItWorksSteps() {
        revealedHowItWorksRows = 0
        guard !reduceMotion else {
            revealedHowItWorksRows = 3
            return
        }
        for index in 0 ..< 3 {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(MotionTokens.staggerDelay(index: index)))
                withAnimation(MotionTokens.springSnappy) {
                    revealedHowItWorksRows = index + 1
                }
            }
        }
    }
}