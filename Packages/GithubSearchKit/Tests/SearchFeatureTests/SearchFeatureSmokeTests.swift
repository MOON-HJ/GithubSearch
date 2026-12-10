import Testing
@testable import SearchFeature

struct SearchFeatureSmokeTests {
  @Test func moduleIsLinked() {
    #expect(SearchFeatureModule.name == "SearchFeature")
  }
}
