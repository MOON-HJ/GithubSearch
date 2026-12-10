import Foundation
import Synchronization

final class StubURLProtocol: URLProtocol {
  enum Reply: Sendable {
    case response(statusCode: Int, body: Data)
    case failure(URLError.Code)
  }

  private struct State {
    var reply: Reply = .failure(.unknown)
    var requests: [URLRequest] = []
  }

  private static let state = Mutex(State())

  static func stub(_ reply: Reply) {
    state.withLock { $0 = State(reply: reply) }
  }

  static var requests: [URLRequest] {
    state.withLock { $0.requests }
  }

  static func makeSession() -> URLSession {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [StubURLProtocol.self]
    return URLSession(configuration: configuration)
  }

  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    let reply = Self.state.withLock { state in
      state.requests.append(request)
      return state.reply
    }
    switch reply {
    case .response(let statusCode, let body):
      let response = HTTPURLResponse(url: request.url!, statusCode: statusCode, httpVersion: nil, headerFields: nil)!
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: body)
      client?.urlProtocolDidFinishLoading(self)
    case .failure(let code):
      client?.urlProtocol(self, didFailWithError: URLError(code))
    }
  }

  override func stopLoading() {}
}
