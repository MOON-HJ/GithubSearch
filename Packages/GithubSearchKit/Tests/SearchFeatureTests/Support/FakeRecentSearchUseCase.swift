import Foundation
import Domain
import Synchronization

final class FakeRecentSearchUseCase: RecentSearchUseCase {
  private struct State {
    var searches: [RecentSearch]
    var recorded: [String] = []
    var deleted: [RecentSearch] = []
  }

  private let state: Mutex<State>

  init(_ searches: [RecentSearch] = []) {
    state = Mutex(State(searches: searches))
  }

  var recorded: [String] { state.withLock { $0.recorded } }
  var deleted: [RecentSearch] { state.withLock { $0.deleted } }

  func recentSearches() -> [RecentSearch] {
    state.withLock { $0.searches }
  }

  func record(_ keyword: String) {
    state.withLock {
      $0.recorded.append(keyword)
      $0.searches.insert(RecentSearch(keyword: keyword, searchedAt: Date()), at: 0)
    }
  }

  func delete(_ search: RecentSearch) {
    state.withLock {
      $0.deleted.append(search)
      $0.searches.removeAll { $0.keyword == search.keyword }
    }
  }

  func deleteAll() {
    state.withLock { $0.searches = [] }
  }

  func suggestions(for query: String) -> [RecentSearch] {
    state.withLock { state in
      query.isEmpty ? [] : state.searches.filter { $0.keyword.hasPrefix(query) }
    }
  }
}
