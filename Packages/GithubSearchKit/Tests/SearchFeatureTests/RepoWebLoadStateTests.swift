import Foundation
import Testing
@testable import SearchFeature

struct RepoWebLoadStateTests {
  private static let repoURL = URL(string: "https://github.com/swiftlang/swift")!
  private static let linkURL = URL(string: "https://github.com/swiftlang/swift/issues")!

  @Test func startsLoadingWithRepoURL() {
    let sut = RepoWebLoadState(url: Self.repoURL)

    #expect(sut.phase == .loading)
    #expect(sut.retryURL == Self.repoURL)
  }

  @Test func finishShowsPage() {
    var sut = RepoWebLoadState(url: Self.repoURL)

    sut.finish()

    #expect(sut.phase == .loaded)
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
  func connectivityFailureShowsConnectionFailure(code: URLError.Code) {
    var sut = RepoWebLoadState(url: Self.repoURL)

    sut.fail(URLError(code))

    #expect(sut.phase == .failed(.connection))
  }

  @Test func otherFailureShowsGeneralFailure() {
    var sut = RepoWebLoadState(url: Self.repoURL)

    sut.fail(URLError(.badServerResponse))

    #expect(sut.phase == .failed(.general))
  }

  @Test func webKitFailureShowsGeneralFailure() {
    var sut = RepoWebLoadState(url: Self.repoURL)

    sut.fail(NSError(domain: "WebKitErrorDomain", code: 101))

    #expect(sut.phase == .failed(.general))
  }

  @Test func cancellationIsNotFailure() {
    var sut = RepoWebLoadState(url: Self.repoURL)
    sut.finish()

    sut.fail(URLError(.cancelled))
    sut.fail(NSError(domain: "WebKitErrorDomain", code: 102))

    #expect(sut.phase == .loaded)
  }

  @Test func retryLoadsFailedURL() {
    var sut = RepoWebLoadState(url: Self.repoURL)
    sut.finish()
    sut.start()
    sut.fail(URLError(.notConnectedToInternet, userInfo: [NSURLErrorFailingURLErrorKey: Self.linkURL]))

    let url = sut.retry()

    #expect(url == Self.linkURL)
    #expect(sut.phase == .loading)
  }

  @Test func retryLoadsRepoURLWhenFailureHasNoURL() {
    var sut = RepoWebLoadState(url: Self.repoURL)
    sut.fail(URLError(.timedOut))

    let url = sut.retry()

    #expect(url == Self.repoURL)
    #expect(sut.phase == .loading)
  }

  @Test func retryOnlyOncePerFailure() {
    var sut = RepoWebLoadState(url: Self.repoURL)
    sut.fail(URLError(.timedOut))

    let first = sut.retry()
    let second = sut.retry()

    #expect(first == Self.repoURL)
    #expect(second == nil)
    #expect(sut.phase == .loading)
  }

  @Test func retryWithoutFailureReturnsNil() {
    var sut = RepoWebLoadState(url: Self.repoURL)
    sut.finish()

    #expect(sut.retry() == nil)
    #expect(sut.phase == .loaded)
  }

  @Test func startAfterFailureShowsLoading() {
    var sut = RepoWebLoadState(url: Self.repoURL)
    sut.fail(URLError(.timedOut))

    sut.start()

    #expect(sut.phase == .loading)
  }
}
