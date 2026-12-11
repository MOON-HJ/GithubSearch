import SwiftUI
import UIKit

package enum DesignTokens {
  package enum Color {
    package static let primary = SwiftUI.Color(light: 0x5F0080, dark: 0x9B51E0)
    package static let ink = SwiftUI.Color(light: 0x222222, dark: 0xF2F2F2)
    package static let muted = SwiftUI.Color(light: 0x767676, dark: 0xA0A0A0)
    package static let surface = SwiftUI.Color(light: 0xF4F4F4, dark: 0x1C1C1E)
    package static let accent = SwiftUI.Color(light: 0xC4421A, dark: 0xFA622F)
  }

  package enum Spacing {
    package static let xSmall: CGFloat = 4
    package static let small: CGFloat = 8
    package static let medium: CGFloat = 16
    package static let large: CGFloat = 32
  }

  package enum Font {
    package static let title = SwiftUI.Font.headline
    package static let bodyEmphasized = SwiftUI.Font.body.weight(.semibold)
    package static let secondary = SwiftUI.Font.subheadline
    package static let caption = SwiftUI.Font.caption
    package static let accessory = SwiftUI.Font.footnote
    package static let sectionHeader = SwiftUI.Font.footnote.weight(.semibold)
    package static let stateIcon = SwiftUI.Font.largeTitle
    package static let compactStateIcon = SwiftUI.Font.title3
    package static let smallIcon = SwiftUI.Font.caption2.weight(.semibold)
  }

  package enum Size {
    package static let minTouchTarget: CGFloat = 44
  }

  package enum Radius {
    package static let medium: CGFloat = 10
  }
}

private extension SwiftUI.Color {
  init(light: UInt32, dark: UInt32) {
    self.init(uiColor: UIColor { traits in
      UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
    })
  }
}

private extension UIColor {
  convenience init(hex: UInt32) {
    self.init(
      red: CGFloat((hex >> 16) & 0xFF) / 255,
      green: CGFloat((hex >> 8) & 0xFF) / 255,
      blue: CGFloat(hex & 0xFF) / 255,
      alpha: 1
    )
  }
}
