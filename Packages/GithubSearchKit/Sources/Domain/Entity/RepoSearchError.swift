/// 저장소 검색 실패 원인.
public enum RepoSearchError: Error, Equatable, Sendable {
  /// API 요청 제한에 걸림(HTTP 403·429). 잠시 뒤 다시 시도해야 함.
  case rateLimited
  /// 요청이 취소됨(화면을 떠나거나 새 검색으로 대체). 사용자에게 오류로 보이지 않아야 함.
  case cancelled
  /// 단말의 연결 문제(오프라인, 연결 끊김, 응답 시간 초과, 호스트·DNS 실패, 셀룰러 데이터 꺼짐). 연결을 확인한 뒤 다시 시도해야 함.
  case connectivity
  /// 연결 문제가 아닌 연결 실패나 그 밖의 실패 응답.
  case network
  /// 응답 본문을 해석하지 못함.
  case decoding
}
