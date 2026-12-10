import Foundation
import Testing
import Domain
@testable import SearchFeature

@MainActor
struct SearchPresenterTests {
  private let swift = RecentSearch(keyword: "swift", searchedAt: Date(timeIntervalSince1970: 200))
  private let kotlin = RecentSearch(keyword: "kotlin", searchedAt: Date(timeIntervalSince1970: 100))

  @Test func loadsRecentSearchesOnCreation() {
    let sut = SearchPresenter(recentSearchUseCase: FakeRecentSearchUseCase([swift, kotlin]))

    #expect(sut.recentSearches.map(\.keyword) == ["swift", "kotlin"])
    #expect(sut.path.isEmpty)
  }

  @Test func searchRecordsTrimmedKeywordAndPushesResults() {
    let useCase = FakeRecentSearchUseCase([kotlin])
    let sut = SearchPresenter(recentSearchUseCase: useCase)
    sut.query = "  swift "

    sut.search()

    #expect(useCase.recorded == ["swift"])
    #expect(sut.path == [.results("swift")])
    #expect(sut.recentSearches.map(\.keyword) == ["swift", "kotlin"])
  }

  @Test(arguments: ["", "   ", "\n"])
  func blankQueryNeitherRecordsNorPushes(query: String) {
    let useCase = FakeRecentSearchUseCase([kotlin])
    let sut = SearchPresenter(recentSearchUseCase: useCase)
    sut.query = query

    sut.search()

    #expect(useCase.recorded.isEmpty)
    #expect(sut.path.isEmpty)
  }

  @Test func selectingRecentSearchSearchesThatKeyword() {
    let useCase = FakeRecentSearchUseCase([swift, kotlin])
    let sut = SearchPresenter(recentSearchUseCase: useCase)

    sut.select(kotlin)

    #expect(useCase.recorded == ["kotlin"])
    #expect(sut.query == "kotlin")
    #expect(sut.path == [.results("kotlin")])
    #expect(sut.recentSearches.first?.keyword == "kotlin")
  }

  @Test func deleteRemovesItemFromList() {
    let useCase = FakeRecentSearchUseCase([swift, kotlin])
    let sut = SearchPresenter(recentSearchUseCase: useCase)

    sut.delete(swift)

    #expect(useCase.deleted == [swift])
    #expect(sut.recentSearches.map(\.keyword) == ["kotlin"])
  }

  @Test func deleteAllEmptiesList() {
    let sut = SearchPresenter(recentSearchUseCase: FakeRecentSearchUseCase([swift, kotlin]))

    sut.deleteAll()

    #expect(sut.recentSearches.isEmpty)
  }
}
