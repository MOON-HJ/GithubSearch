import Domain
import Observation

@MainActor
@Observable
public final class SearchPresenter {
  public var query = ""
  public var path: [SearchRoute] = []
  public private(set) var recentSearches: [RecentSearch] = []

  private let recentSearchUseCase: any RecentSearchUseCase

  public init(recentSearchUseCase: any RecentSearchUseCase) {
    self.recentSearchUseCase = recentSearchUseCase
    reload()
  }

  public func search() {
    let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !keyword.isEmpty else { return }
    open(keyword)
  }

  public func select(_ search: RecentSearch) {
    query = search.keyword
    open(search.keyword)
  }

  public func delete(_ search: RecentSearch) {
    recentSearchUseCase.delete(search)
    reload()
  }

  public func deleteAll() {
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
