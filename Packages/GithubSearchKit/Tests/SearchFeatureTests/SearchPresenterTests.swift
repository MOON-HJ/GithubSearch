import Foundation
import Testing
import Domain
@testable import SearchFeature

@MainActor
struct SearchPresenterTests {
  private let swift = RecentSearch(keyword: "swift", searchedAt: Date(timeIntervalSince1970: 200))
  private let kotlin = RecentSearch(keyword: "kotlin", searchedAt: Date(timeIntervalSince1970: 100))

  private static let swiftResult = RepoSearchResult(totalCount: 1, repos: [repo("swift")])
  private static let kotlinResult = RepoSearchResult(totalCount: 1, repos: [repo("kotlin")])

  private static func repo(_ name: String) -> GitHubRepo {
    GitHubRepo(id: name.hashValue, name: name, ownerLogin: "owner", avatarURL: nil, htmlURL: URL(string: "https://github.com/owner/\(name)")!)
  }

  private func makeSUT(
    _ recent: FakeRecentSearchUseCase,
    _ results: Result<RepoSearchResult, RepoSearchError>...
  ) -> (SearchPresenter, FakeSearchReposUseCase) {
    let repos = FakeSearchReposUseCase(results)
    return (SearchPresenter(recentSearchUseCase: recent, searchReposUseCase: repos), repos)
  }

  @Test func loadsRecentSearchesOnCreationAndShowsThem() {
    let (sut, _) = makeSUT(FakeRecentSearchUseCase([swift, kotlin]))

    #expect(sut.recentSearches.map(\.keyword) == ["swift", "kotlin"])
    #expect(sut.content == .recentSearches)
  }

  @Test func searchRecordsTrimmedKeywordAndShowsResultsInPlace() async {
    let recent = FakeRecentSearchUseCase([kotlin])
    let (sut, repos) = makeSUT(recent, .success(Self.swiftResult))
    sut.isFocused = true
    sut.query = "  swift "

    await sut.search()

    #expect(recent.recorded == ["swift"])
    #expect(repos.keywords == ["swift"])
    #expect(sut.query == "swift")
    #expect(sut.isFocused == false)
    #expect(sut.content == .results)
    #expect(sut.results.state == .loaded(totalCountText: "1개 저장소", repos: [Self.repo("swift")]))
    #expect(sut.recentSearches.map(\.keyword) == ["swift", "kotlin"])
  }

  @Test func searchingAgainReplacesResults() async {
    let recent = FakeRecentSearchUseCase()
    let (sut, repos) = makeSUT(recent, .success(Self.swiftResult), .success(Self.kotlinResult))
    sut.query = "swift"
    await sut.search()

    sut.isFocused = true
    sut.query = "kotlin"
    await sut.search()

    #expect(recent.recorded == ["swift", "kotlin"])
    #expect(repos.keywords == ["swift", "kotlin"])
    #expect(sut.results.keyword == "kotlin")
    #expect(sut.content == .results)
  }

  @Test(arguments: ["", "   ", "\n"])
  func blankQueryNeitherRecordsNorSearches(query: String) async {
    let recent = FakeRecentSearchUseCase([kotlin])
    let (sut, repos) = makeSUT(recent, .success(Self.swiftResult))
    sut.query = query

    await sut.search()

    #expect(recent.recorded.isEmpty)
    #expect(repos.keywords.isEmpty)
    #expect(sut.content == .recentSearches)
  }

  @Test func selectingRecentSearchSearchesThatKeyword() async {
    let recent = FakeRecentSearchUseCase([swift, kotlin])
    let (sut, repos) = makeSUT(recent, .success(Self.kotlinResult))

    await sut.select(kotlin)

    #expect(recent.recorded == ["kotlin"])
    #expect(repos.keywords == ["kotlin"])
    #expect(sut.query == "kotlin")
    #expect(sut.content == .results)
    #expect(sut.recentSearches.first?.keyword == "kotlin")
  }

  @Test func focusingWithTypedQueryShowsSuggestionsOverResults() async {
    let (sut, _) = makeSUT(FakeRecentSearchUseCase([kotlin]), .success(Self.swiftResult))
    sut.query = "swift"
    await sut.search()

    sut.isFocused = true

    #expect(sut.content == .suggestions)
    #expect(sut.suggestions.map(\.keyword) == ["swift"])
  }

  @Test func focusingWithoutMatchingSuggestionsKeepsResults() async {
    let (sut, _) = makeSUT(FakeRecentSearchUseCase(), .success(Self.swiftResult))
    sut.query = "swift"
    await sut.search()
    sut.isFocused = true

    sut.query = "zzz"

    #expect(sut.suggestions.isEmpty)
    #expect(sut.content == .results)
  }

  @Test func focusingWithEmptyQueryShowsRecentSearches() async {
    let (sut, _) = makeSUT(FakeRecentSearchUseCase([kotlin]), .success(Self.swiftResult))
    sut.query = "swift"
    await sut.search()
    sut.isFocused = true

    sut.query = ""

    #expect(sut.content == .recentSearches)
  }

  @Test func unfocusedTypedQueryBeforeSearchShowsRecentSearches() {
    let (sut, _) = makeSUT(FakeRecentSearchUseCase([swift]))

    sut.query = "sw"

    #expect(sut.content == .recentSearches)
  }

  @Test func cancelUnfocusesAndRestoresLastSearchedKeyword() async {
    let (sut, _) = makeSUT(FakeRecentSearchUseCase([swift, kotlin]), .success(Self.swiftResult))
    sut.query = "swift"
    await sut.search()
    sut.isFocused = true
    sut.query = "ko"
    #expect(sut.content == .suggestions)

    sut.cancel()

    #expect(sut.isFocused == false)
    #expect(sut.query == "swift")
    #expect(sut.content == .results)
  }

  @Test func cancelBeforeAnySearchClearsQuery() {
    let (sut, _) = makeSUT(FakeRecentSearchUseCase([swift]))
    sut.isFocused = true
    sut.query = "sw"

    sut.cancel()

    #expect(sut.isFocused == false)
    #expect(sut.query == "")
    #expect(sut.content == .recentSearches)
  }

  @Test func deleteRemovesItemFromList() {
    let useCase = FakeRecentSearchUseCase([swift, kotlin])
    let (sut, _) = makeSUT(useCase)

    sut.delete(swift)

    #expect(useCase.deleted == [swift])
    #expect(sut.recentSearches.map(\.keyword) == ["kotlin"])
  }

  @Test func requestingDeleteAllAsksForConfirmationWithoutDeleting() {
    let sut = makeSUT(FakeRecentSearchUseCase([swift, kotlin])).0

    sut.requestDeleteAll()

    #expect(sut.isDeleteAllConfirmationPresented)
    #expect(sut.recentSearches.map(\.keyword) == ["swift", "kotlin"])
  }

  @Test func cancellingDeleteAllKeepsList() {
    let sut = makeSUT(FakeRecentSearchUseCase([swift, kotlin])).0
    sut.requestDeleteAll()

    sut.cancelDeleteAll()

    #expect(!sut.isDeleteAllConfirmationPresented)
    #expect(sut.recentSearches.map(\.keyword) == ["swift", "kotlin"])
  }

  @Test func confirmingDeleteAllEmptiesList() {
    let sut = makeSUT(FakeRecentSearchUseCase([swift, kotlin])).0
    sut.requestDeleteAll()

    sut.confirmDeleteAll()

    #expect(sut.recentSearches.isEmpty)
    #expect(!sut.isDeleteAllConfirmationPresented)
  }

  @Test func typingWhileFocusedShowsSuggestionsAndClearingReturnsToRecentSearches() {
    let swiftUI = RecentSearch(keyword: "swiftui", searchedAt: Date(timeIntervalSince1970: 300))
    let (sut, _) = makeSUT(FakeRecentSearchUseCase([swiftUI, swift, kotlin]))
    sut.isFocused = true
    #expect(sut.content == .recentSearches)

    sut.query = "swift"
    #expect(sut.content == .suggestions)
    #expect(sut.suggestions.map(\.keyword) == ["swiftui", "swift"])

    sut.query = "k"
    #expect(sut.suggestions.map(\.keyword) == ["kotlin"])

    sut.query = "  "
    #expect(sut.content == .recentSearches)
    #expect(sut.suggestions.isEmpty)
    #expect(sut.recentSearches.map(\.keyword) == ["swiftui", "swift", "kotlin"])
  }

  @Test func selectingSuggestionSearchesThatKeyword() async {
    let recent = FakeRecentSearchUseCase([swift, kotlin])
    let (sut, repos) = makeSUT(recent, .success(Self.swiftResult))
    sut.isFocused = true
    sut.query = "sw"

    await sut.select(sut.suggestions[0])

    #expect(recent.recorded == ["swift"])
    #expect(repos.keywords == ["swift"])
    #expect(sut.query == "swift")
    #expect(sut.content == .results)
  }

  @Test(arguments: [("Asia/Seoul", "03. 09."), ("UTC", "03. 08.")])
  func suggestionDateIsMonthDotDayDotInGivenTimeZone(timeZone: String, expected: String) {
    let sut = SearchPresenter(
      recentSearchUseCase: FakeRecentSearchUseCase(),
      searchReposUseCase: FakeSearchReposUseCase(),
      timeZone: TimeZone(identifier: timeZone)!
    )
    let search = RecentSearch(keyword: "swift", searchedAt: Date(timeIntervalSince1970: 1_741_449_600))

    #expect(sut.dateText(for: search) == expected)
  }
}
