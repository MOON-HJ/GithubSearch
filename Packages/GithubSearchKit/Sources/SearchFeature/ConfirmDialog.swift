import DesignSystem
import SwiftUI

struct ConfirmDialog: View {
  let message: String
  let confirmTitle: String
  let onCancel: () -> Void
  let onConfirm: () -> Void

  var body: some View {
    ZStack {
      Color.black.opacity(0.3)
        .ignoresSafeArea()
        .onTapGesture(perform: onCancel)

      VStack(spacing: DesignTokens.Spacing.medium) {
        Text(message)
          .font(.body)
          .foregroundStyle(DesignTokens.Color.ink)
          .multilineTextAlignment(.center)
        HStack(spacing: DesignTokens.Spacing.small) {
          Button(action: onCancel) {
            Text("취소")
              .frame(maxWidth: .infinity)
              .padding(.vertical, DesignTokens.Spacing.small)
              .foregroundStyle(DesignTokens.Color.muted)
              .background(DesignTokens.Color.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.medium))
          }
          Button(action: onConfirm) {
            Text(confirmTitle)
              .frame(maxWidth: .infinity)
              .padding(.vertical, DesignTokens.Spacing.small)
              .foregroundStyle(.white)
              .background(DesignTokens.Color.primary, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.medium))
          }
        }
        .buttonStyle(.plain)
      }
      .padding(DesignTokens.Spacing.medium)
      .background(.background, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.medium))
      .padding(.horizontal, DesignTokens.Spacing.large)
    }
    .accessibilityAddTraits(.isModal)
  }
}
