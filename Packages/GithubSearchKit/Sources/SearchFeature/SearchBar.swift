import DesignSystem
import SwiftUI

struct SearchBar: View {
  @Binding private var text: String
  @Binding private var isFocused: Bool
  private let prompt: String
  private let onSubmit: () -> Void
  private let onCancel: () -> Void
  @FocusState private var isFieldFocused: Bool

  init(
    text: Binding<String>,
    isFocused: Binding<Bool>,
    prompt: String,
    onCancel: @escaping () -> Void,
    onSubmit: @escaping () -> Void
  ) {
    _text = text
    _isFocused = isFocused
    self.prompt = prompt
    self.onCancel = onCancel
    self.onSubmit = onSubmit
  }

  var body: some View {
    HStack(spacing: DesignTokens.Spacing.small) {
      HStack(spacing: DesignTokens.Spacing.xSmall) {
        Image(systemName: "magnifyingglass")
          .foregroundStyle(DesignTokens.Color.muted)
        TextField(prompt, text: $text)
          .focused($isFieldFocused)
          .submitLabel(.search)
          .autocorrectionDisabled()
          .textInputAutocapitalization(.never)
          .onSubmit(onSubmit)
        if !text.isEmpty {
          Button {
            text = ""
            isFieldFocused = true
          } label: {
            Image(systemName: "xmark.circle.fill")
              .foregroundStyle(DesignTokens.Color.muted)
              .frame(minWidth: DesignTokens.Size.minTouchTarget, minHeight: DesignTokens.Size.minTouchTarget)
              .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
          .accessibilityLabel("검색어 지우기")
        }
      }
      .padding(.leading, DesignTokens.Spacing.small)
      .frame(minHeight: DesignTokens.Size.minTouchTarget)
      .background(DesignTokens.Color.surface, in: RoundedRectangle(cornerRadius: DesignTokens.Radius.medium))

      if isFieldFocused {
        Button("취소", action: onCancel)
        .foregroundStyle(DesignTokens.Color.primary)
        .buttonStyle(.plain)
      }
    }
    .animation(.default, value: isFieldFocused)
    .onChange(of: isFieldFocused) { _, focused in isFocused = focused }
    .onChange(of: isFocused) { _, focused in isFieldFocused = focused }
  }
}
