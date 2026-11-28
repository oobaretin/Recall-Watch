import SwiftUI

struct SettingsSectionCard<Content: View>: View {
    let title: String
    var systemImage: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.sm) {
            HStack(spacing: SpacingTokens.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .foregroundStyle(ColorTokens.brandTeal)
                        .contentTransition(.symbolEffect(.replace))
                }
                Text(title)
                    .font(.headline)
            }

            content
        }
        .padding(SpacingTokens.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ColorTokens.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: SpacingTokens.cardRadius, style: .continuous))
    }
}