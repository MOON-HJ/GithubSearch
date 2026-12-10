/// 저장소 검색 규칙.
public protocol SearchReposUseCase: Sendable {
  /// 검색어의 첫 페이지 결과를 돌려줌. 실패하면 `RepoSearchError`를 던짐.
  func search(_ keyword: String) async throws(RepoSearchError) -> RepoSearchResult

  /// `current` 다음 페이지를 불러와 이어 붙인 결과를 돌려줌.
  /// `current.hasNextPage`가 `false`면 요청하지 않고 `current`를 그대로 돌려줌. 실패하면 `RepoSearchError`를 던짐.
  func searchNextPage(_ keyword: String, after current: RepoSearchResult) async throws(RepoSearchError) -> RepoSearchResult
}
