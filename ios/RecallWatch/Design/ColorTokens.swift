import SwiftUI

/// Semantic colors — reuse everywhere instead of raw `.orange` / hex in views.
enum ColorTokens {
    // Brand
    static let brandTeal = Color(red: 0.10, green: 0.55, blue: 0.52)
    static let brandNavy = Color(red: 0.08, green: 0.20, blue: 0.35)
    static let accent = Color.orange

    // Surfaces (adapt to light/dark via system materials where possible)
    static let background = Color(uiColor: .systemBackground)
    static let backgroundSecondary = Color(uiColor: .secondarySystemBackground)
    static let foregroundSecondary = Color(uiColor: .secondaryLabel)

    // Status
    static let success = Color.green
    static let danger = Color.red
    static let successBanner = Color.green.opacity(0.12)
    static let errorBanner = Color.red.opacity(0.12)
    static let warning = Color.orange

    static var brandGradient: LinearGradient {
        LinearGradient(
            colors: [brandTeal, brandNavy],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}