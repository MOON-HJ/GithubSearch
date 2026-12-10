import Foundation

/// GitHub 저장소 하나의 검색 결과 항목.
public struct GitHubRepo: Equatable, Identifiable, Sendable {
  /// GitHub가 부여한 저장소 고유 번호.
  public let id: Int
  /// 저장소 이름(소유자 제외).
  public let name: String
  /// 소유자 계정 이름.
  public let ownerLogin: String
  /// 소유자 아바타 이미지 주소. 응답에 없거나 해석할 수 없으면 `nil`.
  public let avatarURL: URL?
  /// 저장소 웹 페이지 주소.
  public let htmlURL: URL

  public init(id: Int, name: String, ownerLogin: String, avatarURL: URL?, htmlURL: URL) {
    self.id = id
    self.name = name
    self.ownerLogin = ownerLogin
    self.avatarURL = avatarURL
    self.htmlURL = htmlURL
  }
}
