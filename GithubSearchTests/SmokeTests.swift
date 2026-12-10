import Foundation
import Testing
@testable import GithubSearch

struct SmokeTests {
  @MainActor @Test func appContainerBuildsSearchView() {
    let suiteName = "SmokeTests.\(UUID().uuidString)"
    defer { UserDefaults().removePersistentDomain(forName: suiteName) }

    _ = AppContainer(defaults: UserDefaults(suiteName: suiteName)!).makeSearchView()
  }
}
