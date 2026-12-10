import Foundation
import Testing
import Domain
import DomainImpl

struct SearchReposUseCaseTests {
  private static func repos(_ ids: ClosedRange<Int>) -> [GitHubRepo] {
    ids.map { GitHubRepo(id: $0, name: "repo\($0)", ownerLogin: "owner", avatarURL: nil, htmlURL: URL(string: "https://github.com/owner/repo\($0)")!) }
  }

  @Test func firstSearchRequestsFirstPage() async throws {
    let repository = FakeRepoSearchRepository(.success(RepoSearchPage(totalCount: 100, repos: Self.repos(1...30))))
    let sut = DefaultSearchReposUseCase(repository: repository)

    let result = try await sut.search("swift")

    #expect(result == RepoSearchResult(totalCount: 100, repos: Self.repos(1...30), page: 1, hasNextPage: true))
    #expect(repository.calls.map(\.keyword) == ["swift"])
    #expect(repository.calls.map(\.page) == [1])
  }

  @Test func searchPassesRepositoryErrorThrough() async {
    let sut = DefaultSearchReposUseCase(repository: FakeRepoSearchRepository(.failure(.rateLimited)))

    await #expect(throws: RepoSearchError.rateLimited) {
      try await sut.search("swift")
    }
  }

  @Test func nextPageRequestsFollowingPageAndAppends() async throws {
    let repository = FakeRepoSearchRepository(.success(RepoSearchPage(totalCount: 100, repos: Self.repos(31...60))))
    let sut = DefaultSearchReposUseCase(repository: repository)
    let current = RepoSearchResult(totalCount: 100, repos: Self.repos(1...30), page: 1, hasNextPage: true)

    let result = try await sut.searchNextPage("swift", after: current)

    #expect(result == RepoSearchResult(totalCount: 100, repos: Self.repos(1...60), page: 2, hasNextPage: true))
    #expect(repository.calls.map(\.keyword) == ["swift"])
    #expect(repository.calls.map(\.page) == [2])
  }

  @Test(arguments: [
    (totalCount: 60, loaded: 30, next: 31...60),
    (totalCount: 5000, loaded: 990, next: 991...1000),
  ])
  func reachingLoadableCountHasNoNextPage(totalCount: Int, loaded: Int, next: ClosedRange<Int>) async throws {
    let repository = FakeRepoSearchRepository(.success(RepoSearchPage(totalCount: totalCount, repos: Self.repos(next))))
    let sut = DefaultSearchReposUseCase(repository: repository)
    let current = RepoSearchResult(totalCount: totalCount, repos: Self.repos(1...loaded), page: 1, hasNextPage: true)

    let result = try await sut.searchNextPage("swift", after: current)

    #expect(result.repos.count == min(totalCount, 1000))
    #expect(result.hasNextPage == false)
  }

  @Test func emptyNextPageHasNoNextPage() async throws {
    let sut = DefaultSearchReposUseCase(repository: FakeRepoSearchRepository(.success(RepoSearchPage(totalCount: 100, repos: []))))
    let current = RepoSearchResult(totalCount: 100, repos: Self.repos(1...30), page: 1, hasNextPage: true)

    let result = try await sut.searchNextPage("swift", after: current)

    #expect(result == RepoSearchResult(totalCount: 100, repos: Self.repos(1...30), page: 2, hasNextPage: false))
  }

  @Test func noNextPageDoesNotRequest() async throws {
    let repository = FakeRepoSearchRepository(.success(RepoSearchPage(totalCount: 30, repos: Self.repos(1...30))))
    let sut = DefaultSearchReposUseCase(repository: repository)
    let current = RepoSearchResult(totalCount: 30, repos: Self.repos(1...30), page: 1, hasNextPage: false)

    let result = try await sut.searchNextPage("swift", after: current)

    #expect(result == current)
    #expect(repository.calls.isEmpty)
  }
}
