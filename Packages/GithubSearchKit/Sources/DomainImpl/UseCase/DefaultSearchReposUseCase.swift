import Domain

public final class DefaultSearchReposUseCase: SearchReposUseCase {
  private static let firstPage = 1

  private let repository: any RepoSearchRepository

  public init(repository: any RepoSearchRepository) {
    self.repository = repository
  }

  public func search(_ keyword: String) async throws(RepoSearchError) -> RepoSearchPage {
    try await repository.search(keyword, page: Self.firstPage)
  }
}
