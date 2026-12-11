/// 상태 화면(오류·결과 없음)에 보일 아이콘, 제목, 안내와 다시 시도 여부.
struct StateMessage: Equatable {
  /// SF Symbol 이름.
  let symbol: String
  /// 무슨 일이 있었는지 한 줄로 알림.
  let title: String
  /// 사용자가 할 일. 없으면 nil.
  let guidance: String?
  /// 다시 시도 버튼을 보일지.
  let showsRetry: Bool
}

extension StateMessage {
  var announcement: String {
    guard let guidance else { return title }
    return "\(title). \(guidance)"
  }
}

extension StateMessage {
  private static let retryLater = "잠시 후 다시 시도해 주세요."
  private static let warningSymbol = "exclamationmark.triangle"

  private static let noConnection = StateMessage(
    symbol: "wifi.slash",
    title: "인터넷에 연결되어 있지 않습니다",
    guidance: "연결을 확인한 뒤 다시 시도해 주세요.",
    showsRetry: true
  )

  static let empty = StateMessage(
    symbol: "magnifyingglass",
    title: "검색 결과가 없습니다",
    guidance: "철자를 확인하거나 다른 검색어로 검색해 보세요.",
    showsRetry: false
  )

  static let nextPageFailed = StateMessage(
    symbol: warningSymbol,
    title: "다음 결과를 불러오지 못했습니다",
    guidance: nil,
    showsRetry: true
  )

  init(_ failure: SearchResultFailure) {
    switch failure {
    case .rateLimited:
      self.init(symbol: "clock", title: "요청 한도를 넘었습니다", guidance: Self.retryLater, showsRetry: true)
    case .connection:
      self = Self.noConnection
    case .general:
      self.init(symbol: Self.warningSymbol, title: "검색 결과를 불러오지 못했습니다", guidance: Self.retryLater, showsRetry: true)
    }
  }

  init(_ failure: RepoWebFailure) {
    switch failure {
    case .connection:
      self = Self.noConnection
    case .general:
      self.init(symbol: Self.warningSymbol, title: "페이지를 불러오지 못했습니다", guidance: Self.retryLater, showsRetry: true)
    }
  }
}
