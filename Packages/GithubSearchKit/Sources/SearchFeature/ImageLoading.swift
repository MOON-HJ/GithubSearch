import Foundation
import UIKit

/// URL의 이미지를 표시 크기에 맞춰 돌려주는 로더.
protocol ImageLoading: Sendable {
  /// 캐시에 있는 이미지. 네트워크를 쓰지 않고 바로 돌려주며, 없으면 nil.
  func cachedImage(for url: URL, maxPixelSize: Int) -> UIImage?
  /// 긴 변이 `maxPixelSize` 픽셀 이하로 줄인 이미지. 받기·해석에 실패하면 throws.
  func image(for url: URL, maxPixelSize: Int) async throws -> UIImage
}

/// 이미지 원본 데이터를 받는 곳.
protocol ImageDataFetching: Sendable {
  /// URL의 원본 데이터. 연결 실패 시 throws.
  func fetchImageData(from url: URL) async throws -> Data
}

extension URLSession: ImageDataFetching {
  func fetchImageData(from url: URL) async throws -> Data {
    try await data(from: url).0
  }
}

/// 이미지 로딩 실패.
enum ImageLoadingError: Error, Equatable {
  /// 받은 데이터를 이미지로 해석하지 못함.
  case undecodable
}

/// 캐시를 먼저 보고, 같은 키의 진행 중 요청을 하나로 합쳐 받는 이미지 로더. 기다리던 호출이 취소돼도 받기는 끝까지 해 캐시에 넣음.
public actor ImageLoader: ImageLoading {
  private let fetcher: any ImageDataFetching
  private let cache: any ImageCaching
  private var inFlight: [ImageCacheKey: Task<UIImage, any Error>] = [:]

  public init() {
    self.init(fetcher: URLSession.shared, cache: LRUImageCache())
  }

  init(fetcher: any ImageDataFetching, cache: any ImageCaching) {
    self.fetcher = fetcher
    self.cache = cache
  }

  nonisolated func cachedImage(for url: URL, maxPixelSize: Int) -> UIImage? {
    cache.image(for: ImageCacheKey(url: url, maxPixelSize: maxPixelSize))
  }

  func image(for url: URL, maxPixelSize: Int) async throws -> UIImage {
    let key = ImageCacheKey(url: url, maxPixelSize: maxPixelSize)
    if let cached = cache.image(for: key) {
      return cached
    }
    if let running = inFlight[key] {
      return try await running.value
    }
    let task = Task { [fetcher, cache] in
      let data = try await fetcher.fetchImageData(from: url)
      guard let image = ImageDownsampler.image(from: data, maxPixelSize: maxPixelSize),
            let cgImage = image.cgImage
      else {
        throw ImageLoadingError.undecodable
      }
      cache.insert(image, for: key, cost: cgImage.width * cgImage.height * 4)
      return image
    }
    inFlight[key] = task
    defer { inFlight[key] = nil }
    return try await task.value
  }
}
