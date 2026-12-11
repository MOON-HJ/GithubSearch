import Foundation
import Testing
import Domain
@testable import Data

@Suite(.serialized)
struct GitHubRepoSearchRepositoryTests {
  private let sut = GitHubRepoSearchRepository(session: StubURLProtocol.makeSession())

  private let responseJSON = Data("""
  {
    "total_count": 266714,
    "items": [
      {
        "id": 44838949,
        "name": "swift",
        "html_url": "https://github.com/swiftlang/swift",
        "owner": { "login": "swiftlang", "avatar_url": "https://avatars.githubusercontent.com/u/42816656?v=4" }
      }
    ]
  }
  """.utf8)

  @Test func requestsSearchEndpointWithEncodedKeywordAndPage() async throws {
    StubURLProtocol.stub(.response(statusCode: 200, body: responseJSON))

    _ = try await sut.search("c++ ui", page: 2)

    let url = try #require(StubURLProtocol.requests.first?.url)
    #expect(url.absoluteString == "https://api.github.com/search/repositories?q=c%2B%2B%20ui&page=2")
  }

  @Test func convertsResponseToPage() async throws {
    StubURLProtocol.stub(.response(statusCode: 200, body: responseJSON))

    let page = try await sut.search("swift", page: 1)

    #expect(page == RepoSearchPage(
      totalCount: 266714,
      repos: [
        GitHubRepo(
          id: 44838949,
          name: "swift",
          ownerLogin: "swiftlang",
          avatarURL: URL(string: "https://avatars.githubusercontent.com/u/42816656?v=4"),
          htmlURL: URL(string: "https://github.com/swiftlang/swift")!
        ),
      ]
    ))
  }

  @Test(arguments: [403, 429])
  func rateLimitStatusBecomesRateLimited(statusCode: Int) async {
    StubURLProtocol.stub(.response(statusCode: statusCode, body: Data()))

    await #expect(throws: RepoSearchError.rateLimited) {
      try await sut.search("swift", page: 1)
    }
  }

  @Test func requestTimesOutAfter15Seconds() async throws {
    StubURLProtocol.stub(.response(statusCode: 200, body: responseJSON))

    _ = try await sut.search("swift", page: 1)

    let request = try #require(StubURLProtocol.requests.first)
    #expect(request.timeoutInterval == 15)
  }

  @Test(arguments: [
    URLError.Code.notConnectedToInternet,
    .networkConnectionLost,
    .timedOut,
    .cannotFindHost,
    .cannotConnectToHost,
    .dnsLookupFailed,
    .dataNotAllowed,
  ])
  func connectivityFailureBecomesConnectivity(code: URLError.Code) async {
    StubURLProtocol.stub(.failure(code))

    await #expect(throws: RepoSearchError.connectivity) {
      try await sut.search("swift", page: 1)
    }
  }

  @Test func otherConnectionFailureBecomesNetwork() async {
    StubURLProtocol.stub(.failure(.secureConnectionFailed))

    await #expect(throws: RepoSearchError.network) {
      try await sut.search("swift", page: 1)
    }
  }

  @Test func cancellationBecomesCancelled() async {
    StubURLProtocol.stub(.failure(.cancelled))

    await #expect(throws: RepoSearchError.cancelled) {
      try await sut.search("swift", page: 1)
    }
  }

  @Test func otherFailureStatusBecomesNetwork() async {
    StubURLProtocol.stub(.response(statusCode: 500, body: Data()))

    await #expect(throws: RepoSearchError.network) {
      try await sut.search("swift", page: 1)
    }
  }

  @Test func nullAvatarBecomesNilURL() async throws {
    let body = Data("""
    {
      "total_count": 1,
      "items": [
        {
          "id": 1,
          "name": "swift",
          "html_url": "https://github.com/swiftlang/swift",
          "owner": { "login": "swiftlang", "avatar_url": null }
        }
      ]
    }
    """.utf8)
    StubURLProtocol.stub(.response(statusCode: 200, body: body))

    let page = try await sut.search("swift", page: 1)

    #expect(page.repos.map(\.avatarURL) == [nil])
  }

  @Test func missingItemsBecomesDecoding() async {
    StubURLProtocol.stub(.response(statusCode: 200, body: Data(#"{ "total_count": 1 }"#.utf8)))

    await #expect(throws: RepoSearchError.decoding) {
      try await sut.search("swift", page: 1)
    }
  }

  @Test func malformedBodyBecomesDecoding() async {
    StubURLProtocol.stub(.response(statusCode: 200, body: Data("not json".utf8)))

    await #expect(throws: RepoSearchError.decoding) {
      try await sut.search("swift", page: 1)
    }
  }
}
