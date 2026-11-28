import SwiftUI

/// Redacted placeholder row while content loads (under ~400ms perceived wait).
struct LoadingRow: View {
  var body: some View {
    HStack(spacing: SpacingTokens.md) {
      RoundedRectangle(cornerRadius: 8, style: .continuous)
        .fill(ColorTokens.backgroundSecondary)
        .frame(width: 48, height: 48)

      VStack(alignment: .leading, spacing: SpacingTokens.xs) {
        RoundedRectangle(cornerRadius: 4)
          .fill(ColorTokens.backgroundSecondary)
          .frame(height: 14)
        RoundedRectangle(cornerRadius: 4)
          .fill(ColorTokens.backgroundSecondary)
          .frame(width: 120, height: 12)
      }
    }
    .padding(.vertical, SpacingTokens.xs)
    .redacted(reason: .placeholder)
  }
}