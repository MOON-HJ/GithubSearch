import Foundation
import Testing
import DomainImpl
import Domain

struct RecentSearchUseCaseTests {
  private let repository = InMemoryRecentSearchRepository()
  private let clock = StepClock()

  private func makeSUT() -> DefaultRecentSearchUseCase {
    DefaultRecentSearchUseCase(repository: repository, now: clock.now)
  }

  @Test func recordedKeywordComesFirstWithSearchTime() {
    let sut = makeSUT()
    sut.record("swift")
    sut.record("kotlin")

    let list = sut.recentSearches()
    #expect(list.map(\.keyword) == ["kotlin", "swift"])
    #expect(list[0].searchedAt == Date(timeIntervalSince1970: 1_000_060))
  }

  @Test func sameKeywordIgnoringSpacesAndCaseIsKeptOnceAtTopInLastForm() {
    let sut = makeSUT()
    sut.record("swift")
    sut.record("kotlin")
    sut.record("  Swift ")

    #expect(sut.recentSearches().map(\.keyword) == ["Swift", "kotlin"])
  }

  @Test func keepsOnlyTenNewestSearches() {
    let sut = makeSUT()
    for index in 1...11 {
      sut.record("keyword\(index)")
    }

    let keywords = sut.recentSearches().map(\.keyword)
    #expect(keywords.count == 10)
    #expect(keywords.first == "keyword11")
    #expect(!keywords.contains("keyword1"))
  }

  @Test func listsNewestFirstEvenWhenStoredOutOfOrder() {
    repository.stored = [
      RecentSearch(keyword: "old", searchedAt: Date(timeIntervalSince1970: 100)),
      RecentSearch(keyword: "new", searchedAt: Date(timeIntervalSince1970: 300)),
      RecentSearch(keyword: "middle", searchedAt: Date(timeIntervalSince1970: 200)),
    ]

    #expect(makeSUT().recentSearches().map(\.keyword) == ["new", "middle", "old"])
  }

  @Test func deleteRemovesOnlyThatSearch() {
    let sut = makeSUT()
    sut.record("swift")
    sut.record("kotlin")

    sut.delete(sut.recentSearches()[1])

    #expect(sut.recentSearches().map(\.keyword) == ["kotlin"])
    #expect(repository.stored.map(\.keyword) == ["kotlin"])
  }

  @Test func deleteAllRemovesEverySearch() {
    let sut = makeSUT()
    sut.record("swift")
    sut.record("kotlin")

    sut.deleteAll()

    #expect(sut.recentSearches().isEmpty)
    #expect(repository.stored.isEmpty)
  }

  @Test(arguments: ["", "   ", "\n\t "])
  func blankKeywordIsNotRecorded(keyword: String) {
    let sut = makeSUT()
    sut.record(keyword)

    #expect(sut.recentSearches().isEmpty)
  }

  @Test func reRecordingExistingKeywordInFullListKeepsTheOthers() {
    let sut = makeSUT()
    for index in 1...10 {
      sut.record("keyword\(index)")
    }

    sut.record("\tKEYWORD1\n")

    let keywords = sut.recentSearches().map(\.keyword)
    #expect(keywords.count == 10)
    #expect(keywords.first == "KEYWORD1")
    #expect(keywords.last == "keyword2")
    #expect(keywords.filter { $0.lowercased() == "keyword1" }.count == 1)
  }

  @Test func deleteKeepsTheOthersInOrderAndIgnoresCase() {
    let sut = makeSUT()
    sut.record("swift")
    sut.record("kotlin")
    sut.record("dart")

    sut.delete(RecentSearch(keyword: "KOTLIN", searchedAt: .distantPast))

    #expect(sut.recentSearches().map(\.keyword) == ["dart", "swift"])
    #expect(repository.stored.map(\.keyword) == ["dart", "swift"])
  }

  @Test func blankKeywordLeavesExistingSearchesUntouched() {
    let sut = makeSUT()
    sut.record("swift")
    let before = repository.stored

    sut.record("  ")

    #expect(repository.stored == before)
  }

  @Test func listsAtMostTenEvenWhenMoreAreStored() {
    repository.stored = (1...12).map {
      RecentSearch(keyword: "keyword\($0)", searchedAt: Date(timeIntervalSince1970: Double($0)))
    }

    let keywords = makeSUT().recentSearches().map(\.keyword)
    #expect(keywords.count == 10)
    #expect(keywords.first == "keyword12")
    #expect(!keywords.contains("keyword1"))
    #expect(!keywords.contains("keyword2"))
  }

  @Test func suggestsSearchesStartingWithQueryIgnoringCaseNewestFirst() {
    let sut = makeSUT()
    sut.record("Swift")
    sut.record("kotlin")
    sut.record("swiftui")
    sut.record("awesome-swift")

    #expect(sut.suggestions(for: " SWI ").map(\.keyword) == ["swiftui", "Swift"])
  }

  @Test(arguments: ["", "   "])
  func blankQuerySuggestsNothing(query: String) {
    let sut = makeSUT()
    sut.record("swift")

    #expect(sut.suggestions(for: query).isEmpty)
  }
}
