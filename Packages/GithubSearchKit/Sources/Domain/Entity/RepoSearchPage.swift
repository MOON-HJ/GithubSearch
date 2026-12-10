/// 저장소 검색 결과 한 페이지.
public struct RepoSearchPage: Equatable, Sendable {
  /// 검색어에 맞는 저장소 전체 개수. 이 페이지의 항목 수가 아님.
  public let totalCount: Int
  /// 이 페이지의 저장소 목록. API가 돌려준 순서를 유지함.
  public let repos: [GitHubRepo]

  public init(totalCount: Int, repos: [GitHubRepo]) {
    self.totalCount = totalCount
    self.repos = repos
  }
}
