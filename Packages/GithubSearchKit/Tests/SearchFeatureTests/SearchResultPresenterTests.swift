import Foundation
import Testing
import Domain
@testable import SearchFeature

@MainActor
struct SearchResultPresenterTests {
  private let swift = GitHubRepo(
    id: 1,
    name: "swift",
    ownerLogin: "swiftlang",
    avatarURL: URL(string: "https://avatars.githubusercontent.com/u/42816656?v=4"),
    htmlURL: URL(string: "https://github.com/swiftlang/swift")!
  )

  private static func repos(_ ids: ClosedRange<Int>) -> [GitHubRepo] {
    ids.map { GitHubRepo(id: $0, name: "repo\($0)", ownerLogin: "owner", avatarURL: nil, htmlURL: URL(string: "https://github.com/owner/repo\($0)")!) }
  }

  private static let firstPage = RepoSearchResult(totalCount: 100, repos: repos(1...10), page: 1, hasNextPage: true)
  private static let secondPage = RepoSearchResult(totalCount: 100, repos: repos(1...20), page: 2, hasNextPage: true)

  @Test func startsLoadingThenShowsReposWithFormattedCount() async {
    let useCase = FakeSearchReposUseCase(.success(RepoSearchResult(totalCount: 266714, repos: [swift])))
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    #expect(sut.state == .loading)

    await sut.search("swift")

    #expect(sut.state == .loaded(totalCountText: "266,714개 저장소", repos: [swift]))
    #expect(useCase.keywords == ["swift"])
  }

  @Test func countWithoutReposShowsEmpty() async {
    let sut = SearchResultPresenter(searchReposUseCase: FakeSearchReposUseCase(.success(RepoSearchResult(totalCount: 5, repos: []))))

    await sut.search("swift")

    #expect(sut.state == .empty)
  }

  @Test func zeroResultsShowsEmpty() async {
    let sut = SearchResultPresenter(searchReposUseCase: FakeSearchReposUseCase(.success(RepoSearchResult(totalCount: 0, repos: []))))

    await sut.search("zzzz")

    #expect(sut.state == .empty)
  }

  @Test func rateLimitShowsRateLimitFailure() async {
    let sut = SearchResultPresenter(searchReposUseCase: FakeSearchReposUseCase(.failure(.rateLimited)))

    await sut.search("swift")

    #expect(sut.state == .failed(.rateLimited))
  }

  @Test func connectivityShowsConnectionFailure() async {
    let sut = SearchResultPresenter(searchReposUseCase: FakeSearchReposUseCase(.failure(.connectivity)))

    await sut.search("swift")

    #expect(sut.state == .failed(.connection))
  }

  @Test func nextPageConnectivityShowsNextPageFailure() async {
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), nextPage: [.failure(.connectivity)])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")

    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9])

    #expect(sut.nextPageState == .failed)
  }

  @Test(arguments: [RepoSearchError.network, .decoding])
  func otherFailureShowsGeneralFailure(error: RepoSearchError) async {
    let sut = SearchResultPresenter(searchReposUseCase: FakeSearchReposUseCase(.failure(error)))

    await sut.search("swift")

    #expect(sut.state == .failed(.general))
  }

  @Test func cancellationKeepsLoading() async {
    let sut = SearchResultPresenter(searchReposUseCase: FakeSearchReposUseCase(.failure(.cancelled)))

    await sut.search("swift")

    #expect(sut.state == .loading)
  }

  @Test func retryRequestsAgain() async {
    let useCase = FakeSearchReposUseCase(
      .failure(.network),
      .success(RepoSearchResult(totalCount: 1, repos: [swift]))
    )
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")

    await sut.retry()

    #expect(sut.state == .loaded(totalCountText: "1개 저장소", repos: [swift]))
    #expect(useCase.keywords == ["swift", "swift"])
  }

  @Test func retryShowsLoadingAndIgnoresRepeatedTaps() async {
    let useCase = FakeSearchReposUseCase(
      .failure(.network),
      .success(RepoSearchResult(totalCount: 1, repos: [swift]))
    )
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")

    async let first: Void = sut.retry()
    async let second: Void = sut.retry()
    _ = await (first, second)

    #expect(sut.state == .loaded(totalCountText: "1개 저장소", repos: [swift]))
    #expect(useCase.keywords == ["swift", "swift"])
  }

  @Test func retryWithoutFailureDoesNotRequest() async {
    let useCase = FakeSearchReposUseCase(.success(RepoSearchResult(totalCount: 1, repos: [swift])))
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")

    await sut.retry()

    #expect(useCase.keywords == ["swift"])
  }

  @Test func selectingRepoOpensIt() {
    let sut = SearchResultPresenter(searchReposUseCase: FakeSearchReposUseCase(.success(RepoSearchResult(totalCount: 1, repos: [swift]))))
    #expect(sut.selectedRepo == nil)

    sut.select(swift)

    #expect(sut.selectedRepo == swift)
  }

  @Test func selectingSameRepoAfterGoingBackOpensItAgain() {
    let sut = SearchResultPresenter(searchReposUseCase: FakeSearchReposUseCase(.success(RepoSearchResult(totalCount: 1, repos: [swift]))))
    sut.select(swift)
    sut.selectedRepo = nil

    sut.select(swift)

    #expect(sut.selectedRepo == swift)
  }

  @Test func rowFiveBeforeEndRequestsNextPage() async {
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), nextPage: [.success(Self.secondPage)])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")

    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[5])

    #expect(useCase.nextPageCalls.count == 1)
    #expect(sut.state == .loaded(totalCountText: "100개 저장소", repos: Self.repos(1...20)))
  }

  @Test func rowBeforeThresholdDoesNotRequestNextPage() async {
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), nextPage: [.success(Self.secondPage)])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")

    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[4])

    #expect(useCase.nextPageCalls.count == 0)
  }

  @Test func loadingNextPageShowsIndicatorAndIgnoresDuplicateRequests() async {
    let gate = Gate()
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), nextPage: [.success(Self.secondPage)], nextPageGate: gate)
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")
    #expect(sut.nextPageState == .idle)

    let first = Task { await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[5]) }
    while useCase.nextPageCalls.count == 0 { await Task.yield() }
    #expect(sut.nextPageState == .loading)
    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9])
    gate.open()
    await first.value

    #expect(useCase.nextPageCalls.count == 1)
    #expect(sut.nextPageState == .idle)
  }

  @Test func nextPageFailureKeepsLoadedReposAndShowsRetry() async {
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), nextPage: [.failure(.network)])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")

    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9])

    #expect(sut.state == .loaded(totalCountText: "100개 저장소", repos: Self.repos(1...10)))
    #expect(sut.nextPageState == .failed)
  }

  @Test func retryNextPageRequestsSamePageAgainAndAppends() async {
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), nextPage: [.failure(.network), .success(Self.secondPage)])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")
    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9])

    await sut.retryNextPage()

    #expect(useCase.nextPageCalls == [Self.firstPage, Self.firstPage])
    #expect(sut.state == .loaded(totalCountText: "100개 저장소", repos: Self.repos(1...20)))
    #expect(sut.nextPageState == .idle)
  }

  @Test func nextPageFailureDoesNotRequestAgainWhileScrolling() async {
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), nextPage: [.failure(.network), .success(Self.secondPage)])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")
    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9])

    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[8])

    #expect(useCase.nextPageCalls.count == 1)
    #expect(sut.nextPageState == .failed)
  }

  @Test func nextPageCancellationDoesNotShowRetry() async {
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), nextPage: [.failure(.cancelled), .success(Self.secondPage)])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")

    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9])

    #expect(sut.nextPageState == .idle)
  }

  @Test func lastPageDoesNotRequestNextPage() async {
    let lastPage = RepoSearchResult(totalCount: 10, repos: Self.repos(1...10), page: 1, hasNextPage: false)
    let useCase = FakeSearchReposUseCase(.success(lastPage), nextPage: [.success(Self.secondPage)])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")

    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9])

    #expect(useCase.nextPageCalls.count == 0)
  }

  private static let kotlinResult = RepoSearchResult(totalCount: 3, repos: repos(31...33), page: 1, hasNextPage: false)

  @Test func searchAgainReplacesResultsAndResetsNextPage() async {
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), .success(Self.kotlinResult), nextPage: [.failure(.network)])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")
    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9])
    #expect(sut.nextPageState == .failed)

    await sut.search("kotlin")

    #expect(useCase.keywords == ["swift", "kotlin"])
    #expect(sut.keyword == "kotlin")
    #expect(sut.state == .loaded(totalCountText: "3개 저장소", repos: Self.repos(31...33)))
    #expect(sut.nextPageState == .idle)
  }

  @Test func searchAgainIgnoresLatePreviousResponse() async {
    let gate = Gate()
    let useCase = FakeSearchReposUseCase(.success(Self.firstPage), .success(Self.kotlinResult), searchGates: ["swift": gate])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    let previous = Task { await sut.search("swift") }
    while useCase.keywords.isEmpty { await Task.yield() }

    await sut.search("kotlin")
    gate.open()
    await previous.value

    #expect(sut.keyword == "kotlin")
    #expect(sut.state == .loaded(totalCountText: "3개 저장소", repos: Self.repos(31...33)))
  }

  @Test func searchAgainIgnoresLatePreviousNextPage() async {
    let gate = Gate()
    let useCase = FakeSearchReposUseCase(
      .success(Self.firstPage),
      .success(Self.kotlinResult),
      nextPage: [.success(Self.secondPage)],
      nextPageGate: gate
    )
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")
    let previous = Task { await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9]) }
    while useCase.nextPageCalls.isEmpty { await Task.yield() }

    await sut.search("kotlin")
    gate.open()
    await previous.value

    #expect(sut.state == .loaded(totalCountText: "3개 저장소", repos: Self.repos(31...33)))
    #expect(sut.nextPageState == .idle)
  }

  @Test func searchAgainIgnoresLatePreviousFailure() async {
    let gate = Gate()
    let useCase = FakeSearchReposUseCase(.failure(.network), .success(Self.kotlinResult), searchGates: ["swift": gate])
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    let previous = Task { await sut.search("swift") }
    while useCase.keywords.isEmpty { await Task.yield() }

    await sut.search("kotlin")
    gate.open()
    await previous.value

    #expect(sut.state == .loaded(totalCountText: "3개 저장소", repos: Self.repos(31...33)))
  }

  @Test func searchAgainIgnoresLatePreviousNextPageFailure() async {
    let gate = Gate()
    let useCase = FakeSearchReposUseCase(
      .success(Self.firstPage),
      .success(Self.kotlinResult),
      nextPage: [.failure(.network)],
      nextPageGate: gate
    )
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")
    let previous = Task { await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9]) }
    while useCase.nextPageCalls.isEmpty { await Task.yield() }

    await sut.search("kotlin")
    gate.open()
    await previous.value

    #expect(sut.state == .loaded(totalCountText: "3개 저장소", repos: Self.repos(31...33)))
    #expect(sut.nextPageState == .idle)
  }

  @Test func searchAgainShowsLoadingAndDropsPreviousResultsWhilePending() async {
    let gate = Gate()
    let useCase = FakeSearchReposUseCase(
      .success(Self.firstPage),
      .success(Self.kotlinResult),
      nextPage: [.success(Self.secondPage)],
      searchGates: ["kotlin": gate]
    )
    let sut = SearchResultPresenter(searchReposUseCase: useCase)
    await sut.search("swift")
    let pending = Task { await sut.search("kotlin") }
    while useCase.keywords.count < 2 { await Task.yield() }

    #expect(sut.state == .loading)
    await sut.loadNextPageIfNeeded(currentRepo: Self.repos(1...10)[9])
    #expect(useCase.nextPageCalls.isEmpty)

    gate.open()
    await pending.value
    #expect(sut.state == .loaded(totalCountText: "3개 저장소", repos: Self.repos(31...33)))
  }
}
