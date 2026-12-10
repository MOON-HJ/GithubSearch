import Domain
import Synchronization

final class FakeRepoSearchRepository: RepoSearchRepository {
  private struct State {
    var result: Result<RepoSearchPage, RepoSearchError>
    var calls: [(keyword: String, page: Int)] = []
  }

  private let state: Mutex<State>

  init(result: Result<RepoSearchPage, RepoSearchError>) {
    state = Mutex(State(result: result))
  }

  var calls: [(keyword: String, page: Int)] {
    state.withLock { $0.calls }
  }

  func search(_ keyword: String, page: Int) async throws(RepoSearchError) -> RepoSearchPage {
    let result = state.withLock { state in
      state.calls.append((keyword, page))
      return state.result
    }
    return try result.get()
  }
}
