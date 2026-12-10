import Domain
import Synchronization

final class InMemoryRecentSearchRepository: RecentSearchRepository {
  private let state: Mutex<[RecentSearch]>

  init(_ stored: [RecentSearch] = []) {
    state = Mutex(stored)
  }

  var stored: [RecentSearch] {
    get { state.withLock { $0 } }
    set { state.withLock { $0 = newValue } }
  }

  func load() -> [RecentSearch] {
    stored
  }

  func save(_ searches: [RecentSearch]) {
    stored = searches
  }
}
