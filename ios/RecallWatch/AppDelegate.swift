import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    var pushSync: PushSyncService?

    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        pushSync?.didRegister(pushToken: deviceToken)
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        pushSync?.recordRegistrationFailure(error)
    }
}