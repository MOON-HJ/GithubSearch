import Foundation
import Testing
import UIKit
@testable import SearchFeature

struct LRUImageCacheTests {
  private static let image = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in }

  private static func key(_ n: Int) -> ImageCacheKey {
    ImageCacheKey(url: URL(string: "https://avatars.githubusercontent.com/u/\(n)")!, maxPixelSize: 108)
  }

  @Test func returnsInsertedImageAndNilForUnknownKey() {
    let sut = LRUImageCache()

    sut.insert(Self.image, for: Self.key(1), cost: 4)

    #expect(sut.image(for: Self.key(1)) === Self.image)
    #expect(sut.image(for: Self.key(2)) == nil)
  }

  @Test func sameURLWithDifferentSizeIsDifferentKey() {
    let sut = LRUImageCache()
    let url = Self.key(1).url

    sut.insert(Self.image, for: ImageCacheKey(url: url, maxPixelSize: 108), cost: 4)

    #expect(sut.image(for: ImageCacheKey(url: url, maxPixelSize: 216)) == nil)
  }

  @Test func countLimitEvictsLeastRecentlyInserted() {
    let sut = LRUImageCache(countLimit: 2)

    sut.insert(Self.image, for: Self.key(1), cost: 4)
    sut.insert(Self.image, for: Self.key(2), cost: 4)
    sut.insert(Self.image, for: Self.key(3), cost: 4)

    #expect(sut.image(for: Self.key(1)) == nil)
    #expect(sut.image(for: Self.key(2)) != nil)
    #expect(sut.image(for: Self.key(3)) != nil)
  }

  @Test func readingMakesImageRecentlyUsed() {
    let sut = LRUImageCache(countLimit: 2)
    sut.insert(Self.image, for: Self.key(1), cost: 4)
    sut.insert(Self.image, for: Self.key(2), cost: 4)

    _ = sut.image(for: Self.key(1))
    sut.insert(Self.image, for: Self.key(3), cost: 4)

    #expect(sut.image(for: Self.key(1)) != nil)
    #expect(sut.image(for: Self.key(2)) == nil)
  }

  @Test func costLimitEvictsUntilTotalFits() {
    let sut = LRUImageCache(costLimit: 10)
    sut.insert(Self.image, for: Self.key(1), cost: 4)
    sut.insert(Self.image, for: Self.key(2), cost: 4)

    sut.insert(Self.image, for: Self.key(3), cost: 7)

    #expect(sut.image(for: Self.key(1)) == nil)
    #expect(sut.image(for: Self.key(2)) == nil)
    #expect(sut.image(for: Self.key(3)) != nil)
  }

  @Test func costLimitEvictsLeastRecentlyUsedFirst() {
    let sut = LRUImageCache(costLimit: 10)
    sut.insert(Self.image, for: Self.key(1), cost: 4)
    sut.insert(Self.image, for: Self.key(2), cost: 4)

    _ = sut.image(for: Self.key(1))
    sut.insert(Self.image, for: Self.key(3), cost: 4)

    #expect(sut.image(for: Self.key(1)) != nil)
    #expect(sut.image(for: Self.key(2)) == nil)
    #expect(sut.image(for: Self.key(3)) != nil)
  }

  @Test func imageLargerThanCostLimitIsNotStored() {
    let sut = LRUImageCache(costLimit: 10)
    sut.insert(Self.image, for: Self.key(1), cost: 4)

    sut.insert(Self.image, for: Self.key(2), cost: 11)

    #expect(sut.image(for: Self.key(1)) != nil)
    #expect(sut.image(for: Self.key(2)) == nil)
  }

  @Test func oversizedReinsertRemovesExistingImage() {
    let sut = LRUImageCache(costLimit: 10)
    sut.insert(Self.image, for: Self.key(1), cost: 4)

    sut.insert(Self.image, for: Self.key(1), cost: 11)

    #expect(sut.image(for: Self.key(1)) == nil)
  }

  @Test func reinsertingSameKeyReplacesCost() {
    let sut = LRUImageCache(costLimit: 10)
    sut.insert(Self.image, for: Self.key(1), cost: 8)
    sut.insert(Self.image, for: Self.key(1), cost: 2)

    sut.insert(Self.image, for: Self.key(2), cost: 8)

    #expect(sut.image(for: Self.key(1)) != nil)
    #expect(sut.image(for: Self.key(2)) != nil)
  }

  @Test func memoryWarningRemovesAll() {
    let center = NotificationCenter()
    let sut = LRUImageCache(notificationCenter: center)
    sut.insert(Self.image, for: Self.key(1), cost: 4)

    center.post(name: UIApplication.didReceiveMemoryWarningNotification, object: nil)

    #expect(sut.image(for: Self.key(1)) == nil)
  }

  @Test func removeAllRemovesEveryImage() {
    let sut = LRUImageCache()
    sut.insert(Self.image, for: Self.key(1), cost: 4)
    sut.insert(Self.image, for: Self.key(2), cost: 4)

    sut.removeAll()

    #expect(sut.image(for: Self.key(1)) == nil)
    #expect(sut.image(for: Self.key(2)) == nil)
  }
}
