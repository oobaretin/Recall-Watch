import SwiftUI

struct LegalLinksRow: View {
    var body: some View {
        HStack(spacing: SpacingTokens.md) {
            if let url = AppConfiguration.privacyPolicyURL {
                Link(L10n.Legal.privacy, destination: url)
            }
            if AppConfiguration.privacyPolicyURL != nil, AppConfiguration.termsOfUseURL != nil {
                Text("·")
                    .foregroundStyle(ColorTokens.foregroundSecondary)
            }
            if let url = AppConfiguration.termsOfUseURL {
                Link(L10n.Legal.terms, destination: url)
            }
        }
        .font(.caption)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}