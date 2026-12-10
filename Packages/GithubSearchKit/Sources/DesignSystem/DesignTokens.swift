import SwiftUI

package enum DesignTokens {
  package enum Color {
    package static let primary = SwiftUI.Color(hex: 0x5F0080)
    package static let ink = SwiftUI.Color(hex: 0x222222)
    package static let muted = SwiftUI.Color(hex: 0x999999)
    package static let surface = SwiftUI.Color(hex: 0xF4F4F4)
    package static let accent = SwiftUI.Color(hex: 0xFA622F)
  }

  package enum Spacing {
    package static let xSmall: CGFloat = 4
    package static let small: CGFloat = 8
    package static let medium: CGFloat = 16
    package static let large: CGFloat = 32
  }

  package enum Radius {
    package static let medium: CGFloat = 10
  }
}

private extension SwiftUI.Color {
  init(hex: UInt32) {
    self.init(
      red: Double((hex >> 16) & 0xFF) / 255,
      green: Double((hex >> 8) & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255
    )
  }
}
