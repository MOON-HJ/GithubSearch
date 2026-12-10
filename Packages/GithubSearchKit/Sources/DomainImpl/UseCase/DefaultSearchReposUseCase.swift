import Domain

public final class DefaultSearchReposUseCase: SearchReposUseCase {
  private static let firstPage = 1
  private static let maxLoadableCount = 1000

  private let repository: any RepoSearchRepository

  public init(repository: any RepoSearchRepository) {
    self.repository = repository
  }

  public func search(_ keyword: String) async throws(RepoSearchError) -> RepoSearchResult {
    let page = try await repository.search(keyword, page: Self.firstPage)
    return Self.result(totalCount: page.totalCount, repos: page.repos, page: Self.firstPage, lastPageWasEmpty: page.repos.isEmpty)
  }

  public func searchNextPage(_ keyword: String, after current: RepoSearchResult) async throws(RepoSearchError) -> RepoSearchResult {
    guard current.hasNextPage else { return current }
    let nextPage = current.page + 1
    let page = try await repository.search(keyword, page: nextPage)
    return Self.result(
      totalCount: page.totalCount,
      repos: current.repos + page.repos,
      page: nextPage,
      lastPageWasEmpty: page.repos.isEmpty
    )
  }

  private static func result(totalCount: Int, repos: [GitHubRepo], page: Int, lastPageWasEmpty: Bool) -> RepoSearchResult {
    let hasNextPage = !lastPageWasEmpty && repos.count < min(totalCount, maxLoadableCount)
    return RepoSearchResult(totalCount: totalCount, repos: repos, page: page, hasNextPage: hasNextPage)
  }
}
