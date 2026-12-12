import Foundation

/// User-facing copy — keys live in `Localizable.xcstrings`.
enum L10n {
    private static func s(_ key: String, comment: StaticString = "") -> String {
        String(localized: String.LocalizationValue(key), comment: comment)
    }

    enum Tab {
        static var scan: String { s("tab.scan", comment: "Main tab") }
        static var watchlist: String { s("tab.watchlist", comment: "Main tab") }
        static var alerts: String { s("tab.alerts", comment: "Main tab") }
        static var settings: String { s("tab.settings", comment: "Main tab") }
    }

    enum Nav {
        static var scan: String { s("nav.scan") }
        static var watchlist: String { s("nav.watchlist") }
        static var alerts: String { s("nav.alerts") }
        static var settings: String { s("nav.settings") }
        static var recallDetail: String { s("nav.recallDetail") }
        static var paywall: String { s("nav.paywall") }
    }

    enum Action {
        static var scanBarcode: String { s("action.scanBarcode") }
        static var checkRecalls: String { s("action.checkRecalls") }
        static var checkAllRecalls: String { s("action.checkAllRecalls") }
        static var checking: String { s("action.checking") }
        static var checkForRecalls: String { s("action.checkForRecalls") }
        static var scanProduct: String { s("action.scanProduct") }
        static var scanFirstProduct: String { s("action.scanFirstProduct") }
        static var upgradePro: String { s("action.upgradePro") }
        static var close: String { s("action.close") }
        static var remove: String { s("action.remove") }
        static var cancel: String { s("action.cancel") }
        static var tryAgain: String { s("action.tryAgain") }
        static var restorePurchases: String { s("action.restorePurchases") }
        static var enableNotifications: String { s("action.enableNotifications") }
        static var notNow: String { s("action.notNow") }
        static var getStarted: String { s("action.getStarted") }
        static var `continue`: String { s("action.continue") }
        static var turnOnAlerts: String { s("action.turnOnAlerts") }
        static var skip: String { s("action.skip") }
        static var dismissAlert: String { s("action.dismissAlert") }
        static var dismissError: String { s("action.dismissError") }
        static var removeFromWatchlist: String { s("action.removeFromWatchlist") }
        static var expandProductDetails: String { s("action.expandProductDetails") }
    }

    enum Empty {
        static var watchlistTitle: String { s("empty.watchlist.title") }
        static var watchlistMessage: String { s("empty.watchlist.message") }
        static var alertsTitle: String { s("empty.alerts.title") }
        static var alertsNoItems: String { s("empty.alerts.message.emptyWatchlist") }
        static var alertsHasItems: String { s("empty.alerts.message.hasItems") }
        static var plansTitle: String { s("empty.plans.title") }
    }

    enum Scan {
        static var heroSubtitle: String { s("scan.hero.subtitle") }
        static var manualEntry: String { s("scan.manual.entry") }
        static var manualLookup: String { s("scan.manual.lookup") }
        static var manualField: String { s("scan.manual.field") }
        static var heroTitle: String { s("scan.hero.title") }
        static var heroLoading: String { s("scan.hero.loading") }
        static var scannerUnavailable: String { s("scan.scanner.unavailable") }
        static func addedToWatchlist(_ name: String) -> String {
            String(format: s("scan.addedToWatchlist"), name)
        }
    }

    enum Settings {
        static var sectionAlerts: String { s("settings.section.alerts") }
        static var sectionAccount: String { s("settings.section.account") }
        static var notifications: String { s("settings.notifications") }
        static var howMonitoring: String { s("settings.howMonitoring") }
        static var plan: String { s("settings.plan") }
        static var planPro: String { s("settings.plan.pro") }
        static var planFree: String { s("settings.plan.free") }
        static var seePro: String { s("settings.seePro") }
        static var about: String { s("settings.about") }
        static var showOnboarding: String { s("settings.showOnboarding") }
    }

    enum Paywall {
        static var goPro: String { s("paywall.goPro") }
        static var subtitle: String { s("paywall.subtitle") }
        static var included: String { s("paywall.included") }
        static var choosePlan: String { s("paywall.choosePlan") }
        static var legal: String { s("paywall.legal") }
        static var bestValue: String { s("paywall.bestValue") }
    }

    enum Onboarding {
        static var appName: String { s("onboarding.appName") }
        static var welcome: String { s("onboarding.welcome") }
        static var howItWorks: String { s("onboarding.howItWorks") }
        static var goodToKnow: String { s("onboarding.goodToKnow") }
        static var disclaimer: String { s("onboarding.disclaimer") }
        static var freePlan: String { s("onboarding.freePlan") }
        static var proPlan: String { s("onboarding.proPlan") }
        static var stayAhead: String { s("onboarding.stayAhead") }
        static var notifyCloud: String { s("onboarding.notify.cloud") }
        static var notifyLocal: String { s("onboarding.notify.local") }
        static var stepScan: String { s("onboarding.step.scan") }
        static var stepScanDetail: String { s("onboarding.step.scan.detail") }
        static var stepWatchlist: String { s("onboarding.step.watchlist") }
        static var stepWatchlistDetail: String { s("onboarding.step.watchlist.detail") }
        static var stepAlerts: String { s("onboarding.step.alerts") }
        static var stepAlertsDetail: String { s("onboarding.step.alerts.detail") }
    }

    enum Detail {
        static var fdaDisclaimer: String { s("detail.fdaDisclaimer") }
        static var openFDA: String { s("detail.openFDA") }
        static var noMatches: String { s("detail.noMatches") }
        static var recallMatches: String { s("detail.recallMatches") }
        static var heuristic: String { s("detail.heuristic") }
    }

    enum Card {
        static var likelyMatch: String { s("card.likelyMatch") }
        static var possibleMatch: String { s("card.possibleMatch") }
        static var likelyShort: String { s("card.likelyShort") }
        static var possibleShort: String { s("card.possibleShort") }
        static var opensRecall: String { s("card.opensRecall") }
        static func onYourList(_ name: String) -> String {
            String(format: s("card.onYourList"), name)
        }
    }

    enum Lookup {
        static var lookingUp: String { s("lookup.lookingUp") }
    }

    enum Legal {
        static var privacy: String { s("legal.privacy") }
        static var terms: String { s("legal.terms") }
    }

    static func watchlistFreeCount(current: Int, limit: Int) -> String {
        String(format: s("watchlist.freeCount"), current, limit)
    }

    static var watchlistRemoveConfirm: String { s("watchlist.remove.confirm") }
}