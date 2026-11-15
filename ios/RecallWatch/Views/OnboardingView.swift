import SwiftUI

struct OnboardingView: View {
    var onFinish: (_ enableNotifications: Bool, _ openScanTab: Bool) -> Void

    @State private var page = 0
    private let pageCount = 4

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.55, blue: 0.52),
                    Color(red: 0.08, green: 0.20, blue: 0.35),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    welcomePage.tag(0)
                    howItWorksPage.tag(1)
                    trustPage.tag(2)
                    notificationsPage.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .frame(maxHeight: .infinity)

                footer
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 12) {
            Button(action: primaryAction) {
                Text(primaryTitle)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.orange)

            if page < pageCount - 1 {
                Button("Skip") {
                    onFinish(false, false)
                }
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
    }

    private var primaryTitle: String {
        switch page {
        case 0: return "Get started"
        case 1, 2: return "Continue"
        case 3: return "Turn on alerts"
        default: return "Continue"
        }
    }

    private func primaryAction() {
        if page < pageCount - 1 {
            withAnimation { page += 1 }
        } else {
            onFinish(true, true)
        }
    }

    private var welcomePage: some View {
        VStack(spacing: 20) {
            Spacer()
            Image("BrandLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 140, height: 140)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.25), radius: 16, y: 8)

            Text("Recall Watch")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            Text("Watch pantry products and see when they may match recent FDA food recalls.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.9))
                .padding(.horizontal, 32)
            Spacer()
        }
    }

    private var howItWorksPage: some View {
        VStack(alignment: .leading, spacing: 20) {
            Spacer()
            Text("How it works")
                .font(.title.bold())
                .foregroundStyle(.white)
            onboardingRow(icon: "barcode.viewfinder", title: "Scan", detail: "Scan a barcode or enter a UPC.")
            onboardingRow(icon: "list.bullet.rectangle", title: "Watchlist", detail: "Save brands and products you care about.")
            onboardingRow(icon: "bell.badge", title: "Alerts", detail: "We match your list to FDA enforcement data.")
            Spacer()
        }
        .padding(.horizontal, 28)
    }

    private var trustPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            Text("Good to know")
                .font(.title.bold())
                .foregroundStyle(.white)
            Text("Recall Watch is informational only—not medical or legal advice. Always confirm with the FDA, CPSC when applicable, and the manufacturer before discarding food.")
                .font(.body)
                .foregroundStyle(.white.opacity(0.92))
            Label("Free plan: 10 watchlist items", systemImage: "checkmark.circle.fill")
            Label("Pro: unlimited items and richer alerts", systemImage: "star.circle.fill")
            Spacer()
        }
        .padding(.horizontal, 28)
        .foregroundStyle(.white)
    }

    private var notificationsPage: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 56))
                .foregroundStyle(.orange)
            Text("Stay ahead of recalls")
                .font(.title.bold())
                .foregroundStyle(.white)
            Text("Allow notifications to get recall matches when our server finds new FDA data for items on your watchlist.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.9))
                .padding(.horizontal, 28)
            Button("Not now") {
                onFinish(false, true)
            }
            .font(.subheadline)
            .foregroundStyle(.white.opacity(0.85))
            Spacer()
        }
    }

    private func onboardingRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.orange)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }
}