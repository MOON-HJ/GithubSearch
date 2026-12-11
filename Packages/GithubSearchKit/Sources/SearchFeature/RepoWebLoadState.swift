import Foundation

/// 저장소 웹 페이지의 불러오기 결과와 다시 시도할 위치.
struct RepoWebLoadState: Equatable {
  /// 화면이 보여 줄 불러오기 단계.
  enum Phase: Equatable {
    /// 불러오는 중이거나 아직 결과가 없음.
    case loading
    /// 페이지를 표시함.
    case loaded
    /// 불러오기에 실패함. 다시 시도할 수 있음.
    case failed(RepoWebFailure)
  }

  /// 현재 단계. 처음은 `loading`.
  private(set) var phase: Phase = .loading
  /// 다시 시도할 때 불러올 URL. 마지막으로 실패한 URL, 없으면 저장소 URL.
  private(set) var retryURL: URL

  init(url: URL) {
    retryURL = url
  }

  private static let webKitErrorDomain = "WebKitErrorDomain"
  private static let webKitFrameLoadInterruptedCode = 102
  private static let connectivityErrorCodes: Set<URLError.Code> = [
    .notConnectedToInternet,
    .networkConnectionLost,
    .timedOut,
    .cannotFindHost,
    .cannotConnectToHost,
    .dnsLookupFailed,
    .dataNotAllowed,
  ]

  mutating func start() {
    phase = .loading
  }

  mutating func finish() {
    phase = .loaded
  }

  mutating func fail(_ error: any Error) {
    let error = error as NSError
    if Self.isCancellation(error) { return }
    if let failingURL = error.userInfo[NSURLErrorFailingURLErrorKey] as? URL {
      retryURL = failingURL
    }
    let isConnectivity = error.domain == NSURLErrorDomain && Self.connectivityErrorCodes.contains(URLError.Code(rawValue: error.code))
    phase = .failed(isConnectivity ? .connection : .general)
  }

  mutating func retry() -> URL? {
    guard case .failed = phase else { return nil }
    phase = .loading
    return retryURL
  }

  private static func isCancellation(_ error: NSError) -> Bool {
    (error.domain == NSURLErrorDomain && error.code == NSURLErrorCancelled)
      || (error.domain == webKitErrorDomain && error.code == webKitFrameLoadInterruptedCode)
  }
}

/// 웹 페이지를 불러오지 못한 이유. 화면 안내 문구를 고르는 기준.
enum RepoWebFailure: Equatable {
  /// 단말의 연결 문제(오프라인, 연결 끊김, 응답 시간 초과, 호스트·DNS 실패, 셀룰러 데이터 꺼짐).
  case connection
  /// 그 밖의 실패.
  case general
}
