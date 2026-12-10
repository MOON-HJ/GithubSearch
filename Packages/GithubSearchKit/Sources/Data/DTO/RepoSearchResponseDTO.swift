import Foundation
import Domain

/// GitHub 저장소 검색 API(`GET /search/repositories`) 응답 본문.
struct RepoSearchResponseDTO: Decodable {
  /// 검색어에 맞는 저장소 전체 개수.
  let totalCount: Int
  /// 이 페이지의 저장소 목록.
  let items: [Item]

  /// 응답의 저장소 항목.
  struct Item: Decodable {
    /// 저장소 고유 번호.
    let id: Int
    /// 저장소 이름.
    let name: String
    /// 저장소 웹 페이지 주소.
    let htmlUrl: URL
    /// 소유자 정보.
    let owner: Owner
  }

  /// 저장소 소유자.
  struct Owner: Decodable {
    /// 계정 이름.
    let login: String
    /// 아바타 이미지 주소. 비어 있을 수 있음.
    let avatarUrl: String?
  }

  func toEntity() -> RepoSearchPage {
    RepoSearchPage(
      totalCount: totalCount,
      repos: items.map {
        GitHubRepo(
          id: $0.id,
          name: $0.name,
          ownerLogin: $0.owner.login,
          avatarURL: $0.owner.avatarUrl.flatMap(URL.init(string:)),
          htmlURL: $0.htmlUrl
        )
      }
    )
  }
}
