import DesignSystem
import SwiftUI

struct SearchBar: View {
  @Binding private var text: String
  private let prompt: String
  private let onSubmit: () -> Void
  @FocusState private var isFocused: Bool

  init(text: Binding<String>, prompt: String, onSubmit: @escaping () -> Void) {
    _text = text
    self.prompt = prompt
    self.onSubmit = onSubmit
  }

  var body: some View {
    HStack(spacing: DesignTokens.Spacing.small) {
      HStack(spacing: DesignTokens.Spacing.xSmall) {
        Image(systemName: "magnifyingglass")
          .foregroundStyle(DesignTokens.Color.muted)
        TextField(prompt, text: $text)
          .focused($isFocused)
          .submitLabel(.search)
          .autocorrectionDisabled()
          .textInputAutocapitalization(.never)
          .onSubmit(onSubmit)
        if !text.isEmpty {
          Button {
            text = ""
            isFocused = true
          } label: {
            Image(systemName: "xmark.circle.fill")
              .foregroundStyle(DesignTokens.Color.muted)
          }
          .buttonStyle(.plain)
          .accessibilityLabel("검색어 지우기")
        }
      }
      .padding(.horizontal, DesignTokens.Spacing.small)
      .padding(.vertical, DesignTokens.Spacing.small)
      .background(DesignTokens.Color.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.medium))

      if isFocused {
        Button("취소") {
          text = ""
          isFocused = false
        }
        .foregroundStyle(DesignTokens.Color.primary)
        .buttonStyle(.plain)
      }
    }
    .animation(.default, value: isFocused)
  }
}
