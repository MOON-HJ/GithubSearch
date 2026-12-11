import DesignSystem
import Testing

struct DesignTokenSizeTests {
  @Test func minTouchTargetMeetsHumanInterfaceGuidelines() {
    #expect(DesignTokens.Size.minTouchTarget >= 44)
  }
}
