import SwiftUI

/// Backward-compatible façade — prefer `ColorTokens` / `SpacingTokens` in new code.
enum Theme {
    static var accent: Color { ColorTokens.accent }
    static var brandTeal: Color { ColorTokens.brandTeal }
    static var brandNavy: Color { ColorTokens.brandNavy }
    static var successBanner: Color { ColorTokens.successBanner }
    static var errorBanner: Color { ColorTokens.errorBanner }

    enum Tab {
        static let scan = 0
        static let watchlist = 1
        static let alerts = 2
        static let settings = 3
    }
}