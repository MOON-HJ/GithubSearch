import Foundation
import Synchronization
import UIKit

/// 캐시에서 이미지를 찾는 키. 같은 URL이라도 줄인 크기가 다르면 다른 이미지로 봄.
struct ImageCacheKey: Hashable, Sendable {
  /// 원본 이미지 URL.
  let url: URL
  /// 디코딩할 때 긴 변의 최대 픽셀 수.
  let maxPixelSize: Int
}

/// 디코딩한 이미지를 키로 보관하는 캐시. 무엇을 언제 버릴지는 구현이 정함.
protocol ImageCaching: Sendable {
  /// 키의 이미지. 넣은 적이 없거나 이미 버렸으면 nil.
  func image(for key: ImageCacheKey) -> UIImage?
  /// 이미지를 비용(바이트, 보통 픽셀 수 × 4)과 함께 넣음. 같은 키가 있으면 바꾸고, 비용이 상한보다 크면 넣지 않고 같은 키의 이미지도 버림.
  func insert(_ image: UIImage, for key: ImageCacheKey, cost: Int)
  /// 모든 이미지를 버림.
  func removeAll()
}

/// 비용·개수 상한 안에서 가장 오래 안 쓴 이미지부터 버리는 메모리 캐시. 메모리 경고 알림을 받으면 모두 버림.
final class LRUImageCache: ImageCaching {
  private struct Entry {
    let image: UIImage
    let cost: Int
  }

  private struct State {
    var entries: [ImageCacheKey: Entry] = [:]
    var recentKeys: [ImageCacheKey] = []
    var totalCost = 0
  }

  private let costLimit: Int
  private let countLimit: Int
  private let state = Mutex(State())
  private nonisolated(unsafe) var memoryWarningObserver: (any NSObjectProtocol)?
  private let notificationCenter: NotificationCenter

  init(
    costLimit: Int = 30 * 1024 * 1024,
    countLimit: Int = 200,
    notificationCenter: NotificationCenter = .default
  ) {
    self.costLimit = costLimit
    self.countLimit = countLimit
    self.notificationCenter = notificationCenter
    memoryWarningObserver = notificationCenter.addObserver(
      forName: UIApplication.didReceiveMemoryWarningNotification,
      object: nil,
      queue: nil
    ) { [weak self] _ in
      self?.removeAll()
    }
  }

  deinit {
    if let memoryWarningObserver {
      notificationCenter.removeObserver(memoryWarningObserver)
    }
  }

  func image(for key: ImageCacheKey) -> UIImage? {
    state.withLock { state in
      guard let entry = state.entries[key] else { return nil }
      Self.markRecent(key, in: &state)
      return entry.image
    }
  }

  func insert(_ image: UIImage, for key: ImageCacheKey, cost: Int) {
    state.withLock { state in
      if let old = state.entries.removeValue(forKey: key) {
        state.totalCost -= old.cost
        state.recentKeys.removeAll { $0 == key }
      }
      guard cost <= costLimit else { return }
      state.entries[key] = Entry(image: image, cost: cost)
      state.totalCost += cost
      Self.markRecent(key, in: &state)
      while state.totalCost > costLimit || state.entries.count > countLimit {
        let oldest = state.recentKeys.removeFirst()
        if let removed = state.entries.removeValue(forKey: oldest) {
          state.totalCost -= removed.cost
        }
      }
    }
  }

  func removeAll() {
    state.withLock { $0 = State() }
  }

  private static func markRecent(_ key: ImageCacheKey, in state: inout State) {
    state.recentKeys.removeAll { $0 == key }
    state.recentKeys.append(key)
  }
}
