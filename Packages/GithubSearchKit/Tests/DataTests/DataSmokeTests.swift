import Testing
@testable import Data

struct DataSmokeTests {
  @Test func moduleIsLinked() {
    #expect(DataModule.name == "Data")
  }
}
