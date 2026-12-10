/// 저장소 검색 규칙.
public protocol SearchReposUseCase: Sendable {
  /// 검색어의 첫 페이지 결과를 돌려줌. 실패하면 `RepoSearchError`를 던짐.
  func search(_ keyword: String) async throws(RepoSearchError) -> RepoSearchPage
}
