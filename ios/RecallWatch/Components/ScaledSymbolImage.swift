import SwiftUI
import UIKit

/// SF Symbol sized from a base point value, scaled for Dynamic Type.
struct ScaledSymbolImage: View {
    let systemName: String
    var baseSize: CGFloat = 44

    private var scaledSize: CGFloat {
        UIFontMetrics(forTextStyle: .largeTitle).scaledValue(for: baseSize)
    }

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: scaledSize))
            .symbolRenderingMode(.hierarchical)
    }
}