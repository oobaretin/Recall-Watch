import Foundation
import Security

/// Stable on-device ID (Keychain). Optional Supabase auth user id links the same identity across reinstalls if you enable anonymous auth.
enum DeviceIdentityStore {
    private static let keychainKey = "com.recallwatch.deviceId"
    private static let authUserDefaultsKey = "com.recallwatch.authUserId"

    static var deviceId: String {
        if let existing = readKeychain() { return existing }
        let id = UUID().uuidString
        writeKeychain(id)
        return id
    }

    static var authUserId: String? {
        get { UserDefaults.standard.string(forKey: authUserDefaultsKey) }
        set {
            if let newValue {
                UserDefaults.standard.set(newValue, forKey: authUserDefaultsKey)
            } else {
                UserDefaults.standard.removeObject(forKey: authUserDefaultsKey)
            }
        }
    }

    private static func readKeychain() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data, let id = String(data: data, encoding: .utf8) else {
            return nil
        }
        return id
    }

    private static func writeKeychain(_ value: String) {
        let data = Data(value.utf8)
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainKey,
        ]
        SecItemDelete(deleteQuery as CFDictionary)

        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keychainKey,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock,
        ]
        SecItemAdd(addQuery as CFDictionary, nil)
    }
}