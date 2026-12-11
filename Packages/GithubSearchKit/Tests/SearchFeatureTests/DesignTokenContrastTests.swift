import DesignSystem
import SwiftUI
import Testing
import UIKit

struct DesignTokenContrastTests {
  private static let backgrounds: [(UIUserInterfaceStyle, UIColor)] = [(.light, .white), (.dark, .black)]

  @Test(arguments: backgrounds)
  func textColorsMeetAAOnBackground(style: UIUserInterfaceStyle, background: UIColor) {
    for token in [DesignTokens.Color.ink, DesignTokens.Color.muted, DesignTokens.Color.primary, DesignTokens.Color.accent] {
      #expect(Self.contrast(Self.resolve(token, style), background) >= 4.5)
    }
  }

  @Test(arguments: [UIUserInterfaceStyle.light, .dark])
  func whiteLabelMeetsAAOnPrimary(style: UIUserInterfaceStyle) {
    #expect(Self.contrast(.white, Self.resolve(DesignTokens.Color.primary, style)) >= 4.5)
  }

  @Test func surfaceFollowsAppearance() {
    #expect(Self.luminance(Self.resolve(DesignTokens.Color.surface, .light)) > 0.8)
    #expect(Self.luminance(Self.resolve(DesignTokens.Color.surface, .dark)) < 0.05)
  }

  private static func resolve(_ color: SwiftUI.Color, _ style: UIUserInterfaceStyle) -> UIColor {
    UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
  }

  private static func contrast(_ a: UIColor, _ b: UIColor) -> Double {
    let (l1, l2) = (luminance(a), luminance(b))
    return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
  }

  private static func luminance(_ color: UIColor) -> Double {
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    func linear(_ c: CGFloat) -> Double {
      let c = Double(c)
      return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
    }
    return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
  }
}
