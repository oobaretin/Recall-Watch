import Foundation

enum AppConfiguration {
    /// Cloudflare Worker base URL, e.g. https://recallwatch-api.your-subdomain.workers.dev
    static var workerBaseURL: URL? {
        guard let string = bundleString("WORKER_BASE_URL"),
              let url = URL(string: string),
              !string.isEmpty
        else { return nil }
        return url
    }

    static var supabaseURL: URL? {
        guard let string = bundleString("SUPABASE_URL"), let url = URL(string: string) else { return nil }
        return url
    }

    static var supabaseAnonKey: String? {
        bundleString("SUPABASE_ANON_KEY")
    }

    static var enableCloudChecks: Bool {
        workerBaseURL != nil
    }

    private static func bundleString(_ key: String) -> String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String,
              !value.trimmingCharacters(in: .whitespaces).isEmpty,
              !value.hasPrefix("REPLACE_")
        else { return nil }
        return value
    }
}