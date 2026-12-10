import Data
import Domain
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
    searchPresenter = SearchPresenter(recentSearchUseCase: recentSearchUseCase)
  }

  func makeSearchView() -> some View {
    SearchView(presenter: searchPresenter) { keyword in
      Text("\(keyword) 검색 결과는 #10에서 연결")
        .navigationTitle(keyword)
    }
  }
}
