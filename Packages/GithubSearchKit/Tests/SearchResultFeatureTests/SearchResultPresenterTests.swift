import Foundation
import Testing
import Domain
@testable import SearchResultFeature

@MainActor
struct SearchResultPresenterTests {
  private let swift = GitHubRepo(
    id: 1,
    name: "swift",
    ownerLogin: "swiftlang",
    avatarURL: URL(string: "https://avatars.githubusercontent.com/u/42816656?v=4"),
    htmlURL: URL(string: "https://github.com/swiftlang/swift")!
  )

  @Test func startsLoadingThenShowsReposWithFormattedCount() async {
    let useCase = FakeSearchReposUseCase(.success(RepoSearchPage(totalCount: 266714, repos: [swift])))
    let sut = SearchResultPresenter(keyword: "swift", searchReposUseCase: useCase)
    #expect(sut.state == .loading)

    await sut.load()

    #expect(sut.state == .loaded(totalCountText: "266,714개 저장소", repos: [swift]))
    #expect(useCase.keywords == ["swift"])
  }

  @Test func countWithoutReposShowsEmpty() async {
    let sut = SearchResultPresenter(
      keyword: "swift",
      searchReposUseCase: FakeSearchReposUseCase(.success(RepoSearchPage(totalCount: 5, repos: [])))
    )

    await sut.load()

    #expect(sut.state == .empty)
  }

  @Test func zeroResultsShowsEmpty() async {
    let sut = SearchResultPresenter(
      keyword: "zzzz",
      searchReposUseCase: FakeSearchReposUseCase(.success(RepoSearchPage(totalCount: 0, repos: [])))
    )

    await sut.load()

    #expect(sut.state == .empty)
  }

  @Test func rateLimitShowsRateLimitFailure() async {
    let sut = SearchResultPresenter(keyword: "swift", searchReposUseCase: FakeSearchReposUseCase(.failure(.rateLimited)))

    await sut.load()

    #expect(sut.state == .failed(.rateLimited))
  }

  @Test(arguments: [RepoSearchError.network, .decoding])
  func otherFailureShowsGeneralFailure(error: RepoSearchError) async {
    let sut = SearchResultPresenter(keyword: "swift", searchReposUseCase: FakeSearchReposUseCase(.failure(error)))

    await sut.load()

    #expect(sut.state == .failed(.general))
  }

  @Test func cancellationKeepsLoading() async {
    let sut = SearchResultPresenter(keyword: "swift", searchReposUseCase: FakeSearchReposUseCase(.failure(.cancelled)))

    await sut.load()

    #expect(sut.state == .loading)
  }

  @Test func retryRequestsAgain() async {
    let useCase = FakeSearchReposUseCase(
      .failure(.network),
      .success(RepoSearchPage(totalCount: 1, repos: [swift]))
    )
    let sut = SearchResultPresenter(keyword: "swift", searchReposUseCase: useCase)
    await sut.load()

    await sut.retry()

    #expect(sut.state == .loaded(totalCountText: "1개 저장소", repos: [swift]))
    #expect(useCase.keywords == ["swift", "swift"])
  }

  @Test func loadAfterLoadedDoesNotRequestAgain() async {
    let useCase = FakeSearchReposUseCase(.success(RepoSearchPage(totalCount: 1, repos: [swift])))
    let sut = SearchResultPresenter(keyword: "swift", searchReposUseCase: useCase)
    await sut.load()

    await sut.load()

    #expect(useCase.keywords == ["swift"])
  }

  @Test func loadAfterCancellationRequestsAgain() async {
    let useCase = FakeSearchReposUseCase(
      .failure(.cancelled),
      .success(RepoSearchPage(totalCount: 1, repos: [swift]))
    )
    let sut = SearchResultPresenter(keyword: "swift", searchReposUseCase: useCase)
    await sut.load()

    await sut.load()

    #expect(sut.state == .loaded(totalCountText: "1개 저장소", repos: [swift]))
    #expect(useCase.keywords == ["swift", "swift"])
  }

  @Test(arguments: [
    Result<RepoSearchPage, RepoSearchError>.failure(.network),
    .success(RepoSearchPage(totalCount: 0, repos: [])),
  ])
  func loadAfterFailureOrEmptyDoesNotRequestAgain(result: Result<RepoSearchPage, RepoSearchError>) async {
    let useCase = FakeSearchReposUseCase(result)
    let sut = SearchResultPresenter(keyword: "swift", searchReposUseCase: useCase)
    await sut.load()

    await sut.load()

    #expect(useCase.keywords == ["swift"])
  }

  @Test func selectingRepoOpensIt() {
    let sut = SearchResultPresenter(
      keyword: "swift",
      searchReposUseCase: FakeSearchReposUseCase(.success(RepoSearchPage(totalCount: 1, repos: [swift])))
    )
    #expect(sut.selectedRepo == nil)

    sut.select(swift)

    #expect(sut.selectedRepo == swift)
  }

  @Test func selectingSameRepoAfterGoingBackOpensItAgain() {
    let sut = SearchResultPresenter(
      keyword: "swift",
      searchReposUseCase: FakeSearchReposUseCase(.success(RepoSearchPage(totalCount: 1, repos: [swift])))
    )
    sut.select(swift)
    sut.selectedRepo = nil

    sut.select(swift)

    #expect(sut.selectedRepo == swift)
  }
}
