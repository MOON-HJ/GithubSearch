import Domain
import Foundation
import Observation

@MainActor @Observable
public final class SearchResultPresenter {
  let keyword: String
  private(set) var state: SearchResultState = .loading
  var selectedRepo: GitHubRepo?
  private let searchReposUseCase: any SearchReposUseCase

  public init(keyword: String, searchReposUseCase: any SearchReposUseCase) {
    self.keyword = keyword
    self.searchReposUseCase = searchReposUseCase
  }

  func load() async {
    guard state == .loading else { return }
    do {
      let page = try await searchReposUseCase.search(keyword)
      state = page.repos.isEmpty
        ? .empty
        : .loaded(totalCountText: Self.totalCountText(page.totalCount), repos: page.repos)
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

  func select(_ repo: GitHubRepo) {
    selectedRepo = repo
  }

  private static func totalCountText(_ count: Int) -> String {
    "\(count.formatted(.number.locale(Locale(identifier: "ko_KR"))))개 저장소"
  }
}
