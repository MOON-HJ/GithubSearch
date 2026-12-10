/// 검색 화면에서 push하는 화면.
public enum SearchRoute: Hashable, Sendable {
  /// 검색어 하나의 검색 결과 화면. 검색어는 앞뒤 공백을 지운 값.
  case results(String)
}
