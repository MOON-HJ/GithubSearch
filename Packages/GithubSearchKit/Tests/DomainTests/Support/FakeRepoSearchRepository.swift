import Domain
import Synchronization

final class FakeRepoSearchRepository: RepoSearchRepository {
  private struct State {
    var results: [Result<RepoSearchPage, RepoSearchError>]
    var calls: [(keyword: String, page: Int)] = []
  }

  private let state: Mutex<State>

  init(_ results: Result<RepoSearchPage, RepoSearchError>...) {
    state = Mutex(State(results: results))
  }

  var calls: [(keyword: String, page: Int)] {
    state.withLock { $0.calls }
  }

  func search(_ keyword: String, page: Int) async throws(RepoSearchError) -> RepoSearchPage {
    let result = state.withLock { state in
      state.calls.append((keyword, page))
      return state.results.count > 1 ? state.results.removeFirst() : state.results[0]
    }
    return try result.get()
  }
}
