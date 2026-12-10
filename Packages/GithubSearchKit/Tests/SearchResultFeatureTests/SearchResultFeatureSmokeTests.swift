import Testing
@testable import SearchResultFeature

struct SearchResultFeatureSmokeTests {
  @Test func moduleIsLinked() {
    #expect(SearchResultFeatureModule.name == "SearchResultFeature")
  }
}
