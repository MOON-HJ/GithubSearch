import SwiftUI

struct SkeletonPulse: ViewModifier {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var isDimmed = false

  func body(content: Content) -> some View {
    content
      .redacted(reason: .placeholder)
      .opacity(isDimmed ? 0.4 : 1)
      .allowsHitTesting(false)
      .onAppear {
        guard !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
          isDimmed = true
        }
      }
  }
}
