import Domain
import Foundation
import Observation

@MainActor
@Observable
public final class SearchPresenter {
  var query = "" {
    didSet { reloadSuggestions() }
  }
  var path: [SearchRoute] = []
  private(set) var recentSearches: [RecentSearch] = []
  private(set) var suggestions: [RecentSearch] = []
  var isDeleteAllConfirmationPresented = false

  private let recentSearchUseCase: any RecentSearchUseCase
  private let dateFormatter: DateFormatter

  public init(recentSearchUseCase: any RecentSearchUseCase, timeZone: TimeZone = .current) {
    self.recentSearchUseCase = recentSearchUseCase
    dateFormatter = DateFormatter()
    dateFormatter.locale = Locale(identifier: "en_US_POSIX")
    dateFormatter.timeZone = timeZone
    dateFormatter.dateFormat = "MM. dd."
    reload()
  }

  var isShowingSuggestions: Bool {
    !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }

  func dateText(for search: RecentSearch) -> String {
    dateFormatter.string(from: search.searchedAt)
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
    reloadSuggestions()
  }

  private func reloadSuggestions() {
    suggestions = recentSearchUseCase.suggestions(for: query)
  }
}
