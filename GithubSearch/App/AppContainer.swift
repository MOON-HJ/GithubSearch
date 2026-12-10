import Data
import DomainImpl
import SearchFeature
import SwiftUI

@MainActor
struct AppContainer {
  private let searchPresenter: SearchPresenter

  init(defaults: UserDefaults = .standard) {
    let recentSearchUseCase = DefaultRecentSearchUseCase(
      repository: UserDefaultsRecentSearchRepository(defaults: defaults)
    )
    searchPresenter = SearchPresenter(
      recentSearchUseCase: recentSearchUseCase,
      searchReposUseCase: DefaultSearchReposUseCase(repository: GitHubRepoSearchRepository())
    )
  }

  func makeSearchView() -> some View {
    SearchView(presenter: searchPresenter)
  }
}
