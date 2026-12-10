import Data
import DomainImpl
import SearchFeature
import SearchResultFeature
import SwiftUI

@MainActor
struct AppContainer {
  private let searchPresenter: SearchPresenter
  private let searchReposUseCase: DefaultSearchReposUseCase

  init(defaults: UserDefaults = .standard) {
    let recentSearchUseCase = DefaultRecentSearchUseCase(
      repository: UserDefaultsRecentSearchRepository(defaults: defaults)
    )
    searchPresenter = SearchPresenter(recentSearchUseCase: recentSearchUseCase)
    searchReposUseCase = DefaultSearchReposUseCase(repository: GitHubRepoSearchRepository())
  }

  func makeSearchView() -> some View {
    SearchView(presenter: searchPresenter) { [searchReposUseCase] keyword in
      SearchResultView(presenter: SearchResultPresenter(keyword: keyword, searchReposUseCase: searchReposUseCase))
    }
  }
}
