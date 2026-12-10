import Testing
@testable import GithubSearch

struct SmokeTests {
  @MainActor @Test func contentViewCanBeCreated() {
    _ = ContentView()
  }
}
