import Domain
import Observation

@MainActor
@Observable
public final class SearchPresenter {
  var query = ""
  var path: [SearchRoute] = []
  private(set) var recentSearches: [RecentSearch] = []
  var isDeleteAllConfirmationPresented = false

  private let recentSearchUseCase: any RecentSearchUseCase

  public init(recentSearchUseCase: any RecentSearchUseCase) {
    self.recentSearchUseCase = recentSearchUseCase
    reload()
  }

  func search() {
    let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !keyword.isEmpty else { return }
    open(keyword)
  }

  func select(_ search: RecentSearch) {
    query = search.keyword
    open(search.keyword)
  }

  func delete(_ search: RecentSearch) {
    recentSearchUseCase.delete(search)
    reload()
  }

  func requestDeleteAll() {
    isDeleteAllConfirmationPresented = true
  }

  func cancelDeleteAll() {
    isDeleteAllConfirmationPresented = false
  }

  func confirmDeleteAll() {
    isDeleteAllConfirmationPresented = false
    recentSearchUseCase.deleteAll()
    reload()
  }

  private func open(_ keyword: String) {
    recentSearchUseCase.record(keyword)
    reload()
    path.append(.results(keyword))
  }

  private func reload() {
    recentSearches = recentSearchUseCase.recentSearches()
  }
}
