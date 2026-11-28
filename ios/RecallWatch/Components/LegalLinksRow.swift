import SwiftUI

struct LegalLinksRow: View {
    var body: some View {
        HStack(spacing: SpacingTokens.md) {
            if let url = AppConfiguration.privacyPolicyURL {
                Link("Privacy Policy", destination: url)
            }
            if AppConfiguration.privacyPolicyURL != nil, AppConfiguration.termsOfUseURL != nil {
                Text("·")
                    .foregroundStyle(ColorTokens.foregroundSecondary)
            }
            if let url = AppConfiguration.termsOfUseURL {
                Link("Terms of Use", destination: url)
            }
        }
        .font(.caption)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}