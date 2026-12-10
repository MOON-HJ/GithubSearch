import Domain
import Foundation
import Observation

@MainActor
@Observable
public final class SearchPresenter {
  var query = "" {
    didSet { reloadSuggestions() }
  }
  var isFocused = false
  let results: SearchResultPresenter
  private var searchedKeyword: String?
  private(set) var recentSearches: [RecentSearch] = []
  private(set) var suggestions: [RecentSearch] = []
  var isDeleteAllConfirmationPresented = false

  private let recentSearchUseCase: any RecentSearchUseCase
  private let dateFormatter: DateFormatter

  public init(
    recentSearchUseCase: any RecentSearchUseCase,
    searchReposUseCase: any SearchReposUseCase,
    timeZone: TimeZone = .current
  ) {
    self.recentSearchUseCase = recentSearchUseCase
    results = SearchResultPresenter(searchReposUseCase: searchReposUseCase)
    dateFormatter = DateFormatter()
    dateFormatter.locale = Locale(identifier: "en_US_POSIX")
    dateFormatter.timeZone = timeZone
    dateFormatter.dateFormat = "MM. dd."
    refresh()
  }

  var content: SearchContent {
    if isFocused {
      if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .recentSearches }
      if !suggestions.isEmpty { return .suggestions }
    }
    return searchedKeyword == nil ? .recentSearches : .results
  }

  func dateText(for search: RecentSearch) -> String {
    dateFormatter.string(from: search.searchedAt)
  }

  func search() async {
    let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !keyword.isEmpty else { return }
    await open(keyword)
  }

  func select(_ search: RecentSearch) async {
    await open(search.keyword)
  }

  func cancel() {
    isFocused = false
    query = searchedKeyword ?? ""
  }

  func delete(_ search: RecentSearch) {
    recentSearchUseCase.delete(search)
    refresh()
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
    refresh()
  }

  private func open(_ keyword: String) async {
    recentSearchUseCase.record(keyword)
    refresh()
    query = keyword
    isFocused = false
    searchedKeyword = keyword
    await results.search(keyword)
  }

  private func refresh() {
    recentSearches = recentSearchUseCase.recentSearches()
    reloadSuggestions()
  }

  private func reloadSuggestions() {
    suggestions = recentSearchUseCase.suggestions(for: query)
  }
}
