import Domain
import Foundation
import Observation

@MainActor @Observable
final class SearchResultPresenter {
  private(set) var keyword = ""
  private(set) var state: SearchResultState = .loading
  private(set) var nextPageState: NextPageLoadState = .idle
  var selectedRepo: GitHubRepo?
  private var result: RepoSearchResult?
  private var generation = 0
  private let searchReposUseCase: any SearchReposUseCase
  private static let prefetchDistance = 5

  init(searchReposUseCase: any SearchReposUseCase) {
    self.searchReposUseCase = searchReposUseCase
  }

  func search(_ keyword: String) async {
    self.keyword = keyword
    generation += 1
    result = nil
    nextPageState = .idle
    state = .loading
    await load()
  }

  private func load() async {
    let generation = generation
    do {
      let result = try await searchReposUseCase.search(keyword)
      guard generation == self.generation else { return }
      show(result)
    } catch {
      guard generation == self.generation else { return }
      switch error {
      case .cancelled: break
      case .rateLimited: state = .failed(.rateLimited)
      case .connectivity: state = .failed(.connection)
      case .network, .decoding: state = .failed(.general)
      }
    }
  }

  func retry() async {
    guard case .failed = state else { return }
    state = .loading
    await load()
  }

  func loadNextPageIfNeeded(currentRepo: GitHubRepo) async {
    guard nextPageState == .idle,
          let result,
          let index = result.repos.firstIndex(of: currentRepo),
          index >= result.repos.count - Self.prefetchDistance
    else { return }
    await loadNextPage(after: result)
  }

  func retryNextPage() async {
    guard nextPageState == .failed, let result else { return }
    await loadNextPage(after: result)
  }

  private func loadNextPage(after result: RepoSearchResult) async {
    guard result.hasNextPage else { return }
    let generation = generation
    nextPageState = .loading
    do {
      let next = try await searchReposUseCase.searchNextPage(keyword, after: result)
      guard generation == self.generation else { return }
      nextPageState = .idle
      show(next)
    } catch {
      guard generation == self.generation else { return }
      nextPageState = error == .cancelled ? .idle : .failed
    }
  }

  func select(_ repo: GitHubRepo) {
    selectedRepo = repo
  }

  private func show(_ result: RepoSearchResult) {
    self.result = result
    state = result.repos.isEmpty
      ? .empty
      : .loaded(totalCountText: Self.totalCountText(result.totalCount), repos: result.repos)
  }

  private static func totalCountText(_ count: Int) -> String {
    "\(count.formatted(.number.locale(Locale(identifier: "ko_KR"))))개 저장소"
  }
}
