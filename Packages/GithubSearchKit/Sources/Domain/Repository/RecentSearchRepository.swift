/// 최근 검색어 목록을 기기에 읽고 쓰는 저장소. 정렬·중복 제거·개수 제한은 하지 않고 받은 그대로 보관함.
public protocol RecentSearchRepository: Sendable {
  /// 저장된 목록. 저장된 값이 없거나 읽을 수 없으면 빈 배열.
  func load() -> [RecentSearch]
  /// 목록 전체를 주어진 값으로 바꿈.
  func save(_ searches: [RecentSearch])
}
