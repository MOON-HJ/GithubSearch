import Foundation
import Testing
import Domain
@testable import Data

struct UserDefaultsRecentSearchRepositoryTests {
  private let suiteName = "UserDefaultsRecentSearchRepositoryTests.\(UUID().uuidString)"

  private func makeDefaults() -> UserDefaults {
    UserDefaults(suiteName: suiteName)!
  }

  @Test func savedSearchesAreReadBackByNewInstanceInSameOrder() {
    defer { makeDefaults().removePersistentDomain(forName: suiteName) }
    let searches = [
      RecentSearch(keyword: "swift", searchedAt: Date(timeIntervalSince1970: 200)),
      RecentSearch(keyword: "kotlin", searchedAt: Date(timeIntervalSince1970: 100)),
    ]

    UserDefaultsRecentSearchRepository(defaults: makeDefaults()).save(searches)
    let loaded = UserDefaultsRecentSearchRepository(defaults: makeDefaults()).load()

    #expect(loaded == searches)
  }

  @Test func loadsEmptyListWhenNothingSaved() {
    defer { makeDefaults().removePersistentDomain(forName: suiteName) }

    #expect(UserDefaultsRecentSearchRepository(defaults: makeDefaults()).load().isEmpty)
  }

  @Test func loadsEmptyListWhenStoredValueIsCorrupted() {
    defer { makeDefaults().removePersistentDomain(forName: suiteName) }
    let defaults = makeDefaults()
    defaults.set(Data("not json".utf8), forKey: UserDefaultsRecentSearchRepository.defaultKey)

    #expect(UserDefaultsRecentSearchRepository(defaults: defaults).load().isEmpty)
  }
}
