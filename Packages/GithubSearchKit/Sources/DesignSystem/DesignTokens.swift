import SwiftUI

public enum DesignTokens {
  public enum Color {
    public static let primary = SwiftUI.Color(hex: 0x5F0080)
    public static let ink = SwiftUI.Color(hex: 0x222222)
    public static let muted = SwiftUI.Color(hex: 0x999999)
    public static let surface = SwiftUI.Color(hex: 0xF4F4F4)
    public static let accent = SwiftUI.Color(hex: 0xFA622F)
  }

  public enum Spacing {
    public static let xSmall: CGFloat = 4
    public static let small: CGFloat = 8
  }

  public enum Radius {
    public static let medium: CGFloat = 10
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
