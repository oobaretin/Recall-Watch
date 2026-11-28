import Foundation
import Observation
import RecallWatchCore
import UIKit
import UserNotifications

@Observable
final class PushSyncService: NSObject {
    private(set) var pushTokenHex: String?
    private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined
    private(set) var lastSyncError: String?

    /// Runs on every launch without prompting for notifications.
    func prepareSession() async {
        await SupabaseAuthService.ensureAnonymousUserIfConfigured()
        await refreshNotificationStatus()
    }

    /// After onboarding opt-in or Settings — request permission once if needed, then register with APNs.
    func activatePushAfterUserOptIn() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
        }
        await refreshNotificationStatus()
        await registerWithAPNsIfAllowed()
    }

    /// Subsequent launches: only register if already authorized (no re-prompt).
    func registerWithAPNsIfAllowed() async {
        await refreshNotificationStatus()
        switch authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            await MainActor.run {
                UIApplication.shared.registerForRemoteNotifications()
            }
        case .denied, .notDetermined:
            break
        @unknown default:
            break
        }
    }

    func refreshNotificationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    func didRegister(pushToken: Data) {
        pushTokenHex = pushToken.map { String(format: "%02x", $0) }.joined()
    }

    func recordRegistrationFailure(_ error: Error) {
        lastSyncError = error.localizedDescription
    }

    func clearLastSyncError() {
        lastSyncError = nil
    }

    func syncWithWorker(watchlist: [WatchlistItem], isPro: Bool) async {
        guard let base = AppConfiguration.workerBaseURL else { return }

        lastSyncError = nil
        let deviceId = DeviceIdentityStore.deviceId
        let environment: String = _isDebugAssertConfiguration() ? "sandbox" : "production"

        do {
            try await registerDevice(
                base: base,
                deviceId: deviceId,
                pushToken: pushTokenHex,
                environment: environment,
                isPro: isPro
            )
            try await syncWatchlist(base: base, deviceId: deviceId, watchlist: watchlist)
        } catch {
            lastSyncError = error.localizedDescription
        }
    }

    private func registerDevice(
        base: URL,
        deviceId: String,
        pushToken: String?,
        environment: String,
        isPro: Bool
    ) async throws {
        var body: [String: Any] = [
            "deviceId": deviceId,
            "pushEnvironment": environment,
            "isPro": isPro,
        ]
        if let pushToken { body["pushToken"] = pushToken }
        if let authUserId = DeviceIdentityStore.authUserId { body["authUserId"] = authUserId }

        try await postJSON(base.appendingPathComponent("v1/devices/register"), body: body)
    }

    private func syncWatchlist(base: URL, deviceId: String, watchlist: [WatchlistItem]) async throws {
        let items = watchlist.map { item in
            [
                "id": item.id.uuidString,
                "brand": item.brand,
                "productName": item.productName,
            ]
        }
        let body: [String: Any] = [
            "deviceId": deviceId,
            "items": items,
        ]
        try await postJSON(base.appendingPathComponent("v1/watchlist/sync"), body: body)
    }

    private func postJSON(_ url: URL, body: [String: Any]) async throws {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (_, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200 ..< 300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
    }
}

private func _isDebugAssertConfiguration() -> Bool {
    #if DEBUG
    return true
    #else
    return false
    #endif
}