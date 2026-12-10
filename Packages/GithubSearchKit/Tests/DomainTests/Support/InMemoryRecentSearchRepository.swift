import Domain

final class InMemoryRecentSearchRepository: RecentSearchRepository {
  var stored: [RecentSearch]

  init(_ stored: [RecentSearch] = []) {
    self.stored = stored
  }

  func load() -> [RecentSearch] {
    stored
  }

  func save(_ searches: [RecentSearch]) {
    stored = searches
  }
}
