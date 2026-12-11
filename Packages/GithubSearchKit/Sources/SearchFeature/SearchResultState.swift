import Domain

/// 검색 결과 화면이 보여 줄 상태.
enum SearchResultState: Equatable {
  /// 결과를 불러오는 중. 화면이 처음 뜰 때와 다시 시도할 때의 상태.
  case loading
  /// 결과가 1건 이상 있음.
  /// - totalCountText: 전체 개수를 천 단위 구분 기호와 함께 쓴 문구(예: "266,714개 저장소").
  /// - repos: API가 돌려준 순서의 저장소 목록.
  case loaded(totalCountText: String, repos: [GitHubRepo])
  /// 검색어에 맞는 저장소가 없음.
  case empty
  /// 불러오기에 실패함. 다시 시도할 수 있음.
  case failed(SearchResultFailure)
}

/// 검색 결과를 불러오지 못한 이유. 화면 안내 문구를 고르는 기준.
enum SearchResultFailure: Equatable {
  /// API 요청 제한(403·429). 잠시 뒤 다시 시도하라고 안내함.
  case rateLimited
  /// 단말의 연결 문제. 연결을 확인한 뒤 다시 시도하라고 안내함.
  case connection
  /// 그 밖의 실패(연결 문제가 아닌 연결 실패, 실패 응답, 응답 해석 실패).
  case general
}

/// 결과 목록 끝에서 다음 페이지를 불러오는 상태.
enum NextPageLoadState: Equatable {
  /// 불러오는 중이 아니고 실패도 없음. 끝 근처 행이 보이면 다음 페이지를 요청할 수 있음.
  case idle
  /// 다음 페이지를 불러오는 중. 목록 끝에 스켈레톤 행을 보임.
  case loading
  /// 다음 페이지를 불러오지 못함. 목록 끝에 다시 시도 버튼을 보이고, 버튼을 누르기 전까지 자동으로 다시 요청하지 않음.
  case failed
}
