/// 저장소 검색 실패 원인.
public enum RepoSearchError: Error, Equatable, Sendable {
  /// API 요청 제한에 걸림(HTTP 403·429). 잠시 뒤 다시 시도해야 함.
  case rateLimited
  /// 연결 실패나 그 밖의 실패 응답.
  case network
  /// 응답 본문을 해석하지 못함.
  case decoding
}
