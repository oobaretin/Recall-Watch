import SwiftUI

/// Consistent spacing and touch targets (HIG + WCAG).
enum SpacingTokens {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48

    /// Minimum interactive target (44pt).
    static let minTouch: CGFloat = 44

    static let cardRadius: CGFloat = 16
    static let buttonRadius: CGFloat = 14
    static let screenHorizontal: CGFloat = 20
}