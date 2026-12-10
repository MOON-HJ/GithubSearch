import Domain
import Synchronization

final class FakeSearchReposUseCase: SearchReposUseCase {
  private struct State {
    var results: [Result<RepoSearchResult, RepoSearchError>]
    var nextPageResults: [Result<RepoSearchResult, RepoSearchError>]
    var keywords: [String] = []
    var nextPageCalls: [RepoSearchResult] = []
  }

  private let state: Mutex<State>
  private let nextPageGate: Gate?
  private let searchGates: [String: Gate]

  convenience init(
    _ results: Result<RepoSearchResult, RepoSearchError>...,
    nextPage nextPageResults: [Result<RepoSearchResult, RepoSearchError>] = [],
    nextPageGate: Gate? = nil,
    searchGates: [String: Gate] = [:]
  ) {
    self.init(results, nextPage: nextPageResults, nextPageGate: nextPageGate, searchGates: searchGates)
  }

  init(
    _ results: [Result<RepoSearchResult, RepoSearchError>],
    nextPage nextPageResults: [Result<RepoSearchResult, RepoSearchError>] = [],
    nextPageGate: Gate? = nil,
    searchGates: [String: Gate] = [:]
  ) {
    state = Mutex(State(results: results, nextPageResults: nextPageResults))
    self.nextPageGate = nextPageGate
    self.searchGates = searchGates
  }

  var keywords: [String] {
    state.withLock { $0.keywords }
  }

  var nextPageCalls: [RepoSearchResult] {
    state.withLock { $0.nextPageCalls }
  }

  func search(_ keyword: String) async throws(RepoSearchError) -> RepoSearchResult {
    let result = state.withLock { state in
      state.keywords.append(keyword)
      return state.results.count > 1 ? state.results.removeFirst() : state.results[0]
    }
    await searchGates[keyword]?.wait()
    return try result.get()
  }

  func searchNextPage(_ keyword: String, after current: RepoSearchResult) async throws(RepoSearchError) -> RepoSearchResult {
    let result = state.withLock { state in
      state.nextPageCalls.append(current)
      return state.nextPageResults.count > 1 ? state.nextPageResults.removeFirst() : state.nextPageResults[0]
    }
    await nextPageGate?.wait()
    return try result.get()
  }
}

final class Gate: Sendable {
  private let stream: AsyncStream<Void>
  private let continuation: AsyncStream<Void>.Continuation

  init() {
    (stream, continuation) = AsyncStream.makeStream()
  }

  func wait() async {
    for await _ in stream { return }
  }

  func open() {
    continuation.yield()
    continuation.finish()
  }
}
