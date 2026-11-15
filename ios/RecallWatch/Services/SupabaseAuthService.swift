import Foundation

/// Optional anonymous Supabase session via REST (enable Anonymous sign-in in Supabase dashboard).
enum SupabaseAuthService {
    static func ensureAnonymousUserIfConfigured() async {
        guard let base = AppConfiguration.supabaseURL,
              let anonKey = AppConfiguration.supabaseAnonKey
        else { return }

        if DeviceIdentityStore.authUserId != nil { return }

        let url = base.appendingPathComponent("auth/v1/signup")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(anonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(anonKey)", forHTTPHeaderField: "Authorization")

        let email = "\(UUID().uuidString.lowercased())@anonymous.recallwatch.invalid"
        let password = UUID().uuidString + UUID().uuidString
        let body: [String: Any] = [
            "email": email,
            "password": password,
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { return }
            guard (200 ..< 300).contains(http.statusCode) else { return }
            struct SignupResponse: Decodable {
                struct UserPayload: Decodable { let id: String? }
                let user: UserPayload?
            }
            let decoded = try JSONDecoder().decode(SignupResponse.self, from: data)
            if let id = decoded.user?.id {
                DeviceIdentityStore.authUserId = id
            }
        } catch {
            // Silent fallback: local device id only.
        }
    }
}