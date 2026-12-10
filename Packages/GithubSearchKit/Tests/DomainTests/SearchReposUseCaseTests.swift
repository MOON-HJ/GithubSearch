import Foundation
import Testing
import Domain
import DomainImpl

struct SearchReposUseCaseTests {
  private let page = RepoSearchPage(
    totalCount: 1,
    repos: [GitHubRepo(id: 1, name: "swift", ownerLogin: "swiftlang", avatarURL: nil, htmlURL: URL(string: "https://github.com/swiftlang/swift")!)]
  )

  @Test func firstSearchRequestsFirstPage() async throws {
    let repository = FakeRepoSearchRepository(result: .success(page))
    let sut = DefaultSearchReposUseCase(repository: repository)

    let result = try await sut.search("swift")

    #expect(result == page)
    #expect(repository.calls.map(\.keyword) == ["swift"])
    #expect(repository.calls.map(\.page) == [1])
  }

  @Test func searchPassesRepositoryErrorThrough() async {
    let sut = DefaultSearchReposUseCase(repository: FakeRepoSearchRepository(result: .failure(.rateLimited)))

    await #expect(throws: RepoSearchError.rateLimited) {
      try await sut.search("swift")
    }
  }
}
