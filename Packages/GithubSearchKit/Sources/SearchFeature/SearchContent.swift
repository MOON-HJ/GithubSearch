/// 검색 화면 검색바 아래에 보이는 목록.
enum SearchContent: Equatable, Sendable {
  /// 최근 검색어 목록. 검색 전이거나, 포커스 중 입력이 비었을 때.
  case recentSearches
  /// 입력값으로 시작하는 최근 검색어 제안. 포커스 중 입력이 있고 제안이 하나 이상일 때.
  case suggestions
  /// 마지막으로 검색한 검색어의 결과. 검색한 적이 있고 위 두 경우가 아닐 때.
  case results
}
