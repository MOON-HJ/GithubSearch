import Foundation

/// 최근 검색어 규칙: 앞뒤 공백 제거, 대소문자 무시 중복 제거, 최신순, 최대 10개.
public protocol RecentSearchUseCase: Sendable {
  /// 검색 시각 최신순 목록. 최대 10개.
  func recentSearches() -> [RecentSearch]
  /// 검색어를 맨 위에 기록함. 공백뿐이면 기록하지 않고, 같은 검색어가 있으면 그 항목을 지우고 지금 입력한 형태로 새로 기록함.
  func record(_ keyword: String)
  /// 그 검색어 항목만 지움.
  func delete(_ search: RecentSearch)
  /// 모든 항목을 지움.
  func deleteAll()
}
