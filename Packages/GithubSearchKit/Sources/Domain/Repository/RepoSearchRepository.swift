/// 저장소 검색 결과를 가져오는 저장소.
public protocol RepoSearchRepository: Sendable {
  /// 검색어와 페이지 번호(1부터)로 검색 결과 한 페이지를 돌려줌. 실패하면 `RepoSearchError`를 던짐.
  func search(_ keyword: String, page: Int) async throws(RepoSearchError) -> RepoSearchPage
}
