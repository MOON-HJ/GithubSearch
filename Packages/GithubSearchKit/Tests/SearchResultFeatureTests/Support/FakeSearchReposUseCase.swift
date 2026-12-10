import Domain
import Synchronization

final class FakeSearchReposUseCase: SearchReposUseCase {
  private struct State {
    var results: [Result<RepoSearchPage, RepoSearchError>]
    var keywords: [String] = []
  }

  private let state: Mutex<State>

  init(_ results: Result<RepoSearchPage, RepoSearchError>...) {
    state = Mutex(State(results: results))
  }

  var keywords: [String] {
    state.withLock { $0.keywords }
  }

  func search(_ keyword: String) async throws(RepoSearchError) -> RepoSearchPage {
    let result = state.withLock { state in
      state.keywords.append(keyword)
      return state.results.count > 1 ? state.results.removeFirst() : state.results[0]
    }
    return try result.get()
  }
}
