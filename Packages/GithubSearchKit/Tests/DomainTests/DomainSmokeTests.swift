import Testing
@testable import Domain

struct DomainSmokeTests {
  @Test func moduleIsLinked() {
    #expect(DomainModule.name == "Domain")
  }
}
