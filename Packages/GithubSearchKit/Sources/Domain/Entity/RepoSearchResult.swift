/// 검색어 하나로 지금까지 불러온 저장소 검색 결과. 다음 페이지를 이어 붙일 때마다 새 값이 만들어짐.
public struct RepoSearchResult: Equatable, Sendable {
  /// 검색어에 맞는 저장소 전체 개수. API가 1,000개까지만 돌려주므로 불러올 수 있는 개수보다 클 수 있음.
  public let totalCount: Int
  /// 1페이지부터 지금까지 불러온 저장소를 API가 돌려준 순서대로 이어 붙인 목록.
  public let repos: [GitHubRepo]
  /// 마지막으로 불러온 페이지 번호(1부터).
  public let page: Int
  /// 다음 페이지를 더 요청할 수 있는지. 불러온 개수가 `min(totalCount, 1000)`에 이르거나 빈 페이지를 받으면 `false`.
  public let hasNextPage: Bool

  public init(totalCount: Int, repos: [GitHubRepo], page: Int = 1, hasNextPage: Bool = false) {
    self.totalCount = totalCount
    self.repos = repos
    self.page = page
    self.hasNextPage = hasNextPage
  }
}
