import DesignSystem
import SwiftUI

struct StateMessageView: View {
  enum Size {
    case fullScreen
    case row
  }

  let message: StateMessage
  var size: Size = .fullScreen
  var retry: (() -> Void)?

  var body: some View {
    VStack(spacing: DesignTokens.Spacing.medium) {
      Image(systemName: message.symbol)
        .font(size == .fullScreen ? .largeTitle : .title3)
        .foregroundStyle(DesignTokens.Color.muted)
        .accessibilityHidden(true)
      VStack(spacing: DesignTokens.Spacing.xSmall) {
        Text(message.title)
          .font(size == .fullScreen ? .headline : .subheadline)
          .foregroundStyle(DesignTokens.Color.ink)
        if let guidance = message.guidance {
          Text(guidance)
            .font(.subheadline)
            .foregroundStyle(DesignTokens.Color.muted)
        }
      }
      .multilineTextAlignment(.center)
      .accessibilityElement(children: .combine)
      if message.showsRetry, let retry {
        Button("다시 시도", action: retry)
          .buttonStyle(.borderedProminent)
          .controlSize(.regular)
          .tint(DesignTokens.Color.primary)
      }
    }
    .padding(.horizontal, DesignTokens.Spacing.large)
    .padding(.vertical, size == .row ? DesignTokens.Spacing.medium : 0)
    .frame(maxWidth: .infinity, maxHeight: size == .fullScreen ? .infinity : nil)
    .onAppear { announce() }
    .onChange(of: message) { announce() }
  }

  private func announce() {
    AccessibilityNotification.Announcement(message.announcement).post()
  }
}
