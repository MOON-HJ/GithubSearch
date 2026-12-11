import Foundation
import Synchronization
import Testing
import UIKit
@testable import SearchFeature

struct ImageLoaderTests {
  private static let url = URL(string: "https://avatars.githubusercontent.com/u/1")!
  private static let pngData = UIGraphicsImageRenderer(
    size: CGSize(width: 300, height: 200),
    format: { let f = UIGraphicsImageRendererFormat(); f.scale = 1; return f }()
  ).pngData { context in
    UIColor.red.setFill()
    context.fill(CGRect(x: 0, y: 0, width: 300, height: 200))
  }

  @Test func concurrentRequestsForSameURLFetchOnce() async throws {
    let fetcher = FakeImageDataFetcher(results: [.success(Self.pngData)], held: true)
    let sut = ImageLoader(fetcher: fetcher, cache: SpyImageCache(stores: false))

    let first = Task { try await sut.image(for: Self.url, maxPixelSize: 108) }
    try await waitUntil { await fetcher.requestCount == 1 }
    let second = Task { try await sut.image(for: Self.url, maxPixelSize: 108) }
    for _ in 0..<200 { await Task.yield() }
    await fetcher.release()

    let a = try await first.value
    let b = try await second.value
    #expect(a === b)
    #expect(await fetcher.requestCount == 1)
  }

  @Test func cachedImageSkipsFetch() async throws {
    let fetcher = FakeImageDataFetcher(results: [])
    let cache = LRUImageCache()
    let image = UIImage(data: Self.pngData)!
    cache.insert(image, for: ImageCacheKey(url: Self.url, maxPixelSize: 108), cost: 4)
    let sut = ImageLoader(fetcher: fetcher, cache: cache)

    #expect(sut.cachedImage(for: Self.url, maxPixelSize: 108) === image)
    #expect(try await sut.image(for: Self.url, maxPixelSize: 108) === image)
    #expect(await fetcher.requestCount == 0)
  }

  @Test func failureIsNotCachedAndRetried() async throws {
    let fetcher = FakeImageDataFetcher(results: [.failure(URLError(.notConnectedToInternet)), .success(Self.pngData)])
    let sut = ImageLoader(fetcher: fetcher, cache: LRUImageCache())

    await #expect(throws: URLError.self) { try await sut.image(for: Self.url, maxPixelSize: 108) }
    #expect(sut.cachedImage(for: Self.url, maxPixelSize: 108) == nil)
    _ = try await sut.image(for: Self.url, maxPixelSize: 108)

    #expect(await fetcher.requestCount == 2)
    #expect(sut.cachedImage(for: Self.url, maxPixelSize: 108) != nil)
  }

  @Test func downsamplesToMaxPixelSizeAndCachesPixelCost() async throws {
    let cache = SpyImageCache(stores: true)
    let sut = ImageLoader(fetcher: FakeImageDataFetcher(results: [.success(Self.pngData)]), cache: cache)

    let image = try await sut.image(for: Self.url, maxPixelSize: 108)

    #expect(image.cgImage?.width == 108)
    #expect(image.cgImage?.height == 72)
    #expect(cache.costs == [108 * 72 * 4])
  }

  @Test func differentSizesOfSameURLLoadSeparately() async throws {
    let fetcher = FakeImageDataFetcher(results: [.success(Self.pngData), .success(Self.pngData)])
    let sut = ImageLoader(fetcher: fetcher, cache: LRUImageCache())

    let small = try await sut.image(for: Self.url, maxPixelSize: 108)
    let large = try await sut.image(for: Self.url, maxPixelSize: 216)

    #expect(small.cgImage?.width == 108)
    #expect(large.cgImage?.width == 216)
    #expect(await fetcher.requestCount == 2)
  }

  @Test func undecodableDataThrows() async {
    let sut = ImageLoader(fetcher: FakeImageDataFetcher(results: [.success(Data("x".utf8))]), cache: LRUImageCache())

    await #expect(throws: ImageLoadingError.undecodable) { try await sut.image(for: Self.url, maxPixelSize: 108) }
  }

  @Test func cancelledCallerStillCachesImage() async throws {
    let fetcher = FakeImageDataFetcher(results: [.success(Self.pngData)], held: true)
    let sut = ImageLoader(fetcher: fetcher, cache: LRUImageCache())

    let task = Task { try await sut.image(for: Self.url, maxPixelSize: 108) }
    try await waitUntil { await fetcher.requestCount == 1 }
    task.cancel()
    await fetcher.release()

    try await waitUntil { sut.cachedImage(for: Self.url, maxPixelSize: 108) != nil }
  }

  private func waitUntil(_ condition: () async -> Bool) async throws {
    for _ in 0..<200 {
      if await condition() { return }
      try await Task.sleep(for: .milliseconds(10))
    }
    Issue.record("조건을 기다리다 시간 초과")
  }
}

private actor FakeImageDataFetcher: ImageDataFetching {
  private(set) var requestCount = 0
  private var results: [Result<Data, any Error>]
  private var isHeld: Bool
  private var waiters: [CheckedContinuation<Void, Never>] = []

  init(results: [Result<Data, any Error>], held: Bool = false) {
    self.results = results
    self.isHeld = held
  }

  func fetchImageData(from url: URL) async throws -> Data {
    requestCount += 1
    let result = results.isEmpty ? .failure(URLError(.badServerResponse)) : results.removeFirst()
    if isHeld {
      await withCheckedContinuation { waiters.append($0) }
    }
    try Task.checkCancellation()
    return try result.get()
  }

  func release() {
    isHeld = false
    waiters.forEach { $0.resume() }
    waiters = []
  }
}

private final class SpyImageCache: ImageCaching {
  private let stores: Bool
  private let state = Mutex<(images: [ImageCacheKey: UIImage], costs: [Int])>(([:], []))

  init(stores: Bool) {
    self.stores = stores
  }

  var costs: [Int] { state.withLock { $0.costs } }

  func image(for key: ImageCacheKey) -> UIImage? {
    state.withLock { $0.images[key] }
  }

  func insert(_ image: UIImage, for key: ImageCacheKey, cost: Int) {
    state.withLock {
      $0.costs.append(cost)
      if stores { $0.images[key] = image }
    }
  }

  func removeAll() {
    state.withLock { $0.images = [:] }
  }
}
