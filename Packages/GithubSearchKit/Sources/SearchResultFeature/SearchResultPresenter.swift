import Domain
import Foundation
import Observation

@MainActor @Observable
public final class SearchResultPresenter {
  let keyword: String
  private(set) var state: SearchResultState = .loading
  private(set) var nextPageState: NextPageLoadState = .idle
  var selectedRepo: GitHubRepo?
  private var result: RepoSearchResult?
  private let searchReposUseCase: any SearchReposUseCase
  private static let prefetchDistance = 5

  public init(keyword: String, searchReposUseCase: any SearchReposUseCase) {
    self.keyword = keyword
    self.searchReposUseCase = searchReposUseCase
  }

  func load() async {
    guard state == .loading else { return }
    do {
      let result = try await searchReposUseCase.search(keyword)
      show(result)
    } catch {
      switch error {
      case .cancelled: break
      case .rateLimited: state = .failed(.rateLimited)
      case .network, .decoding: state = .failed(.general)
      }
    }
  }

  func retry() async {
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
    nextPageState = .loading
    do {
      let next = try await searchReposUseCase.searchNextPage(keyword, after: result)
      nextPageState = .idle
      show(next)
    } catch {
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
