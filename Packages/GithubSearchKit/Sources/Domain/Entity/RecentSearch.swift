import Foundation

/// 사용자가 검색을 실행한 검색어 하나와 그 시각.
public struct RecentSearch: Equatable, Codable, Sendable {
  /// 앞뒤 공백을 지운, 사용자가 마지막으로 입력한 형태의 검색어. 비어 있지 않음.
  public let keyword: String
  /// 이 검색어로 마지막에 검색한 시각.
  public let searchedAt: Date

  public init(keyword: String, searchedAt: Date) {
    self.keyword = keyword
    self.searchedAt = searchedAt
  }
}
