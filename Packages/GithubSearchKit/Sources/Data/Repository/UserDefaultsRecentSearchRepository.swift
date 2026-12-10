import Foundation
import Domain

// UserDefaults는 스레드 안전하다고 문서화돼 있지만 SDK에 Sendable 표시가 없어 직접 보증함.
public final class UserDefaultsRecentSearchRepository: RecentSearchRepository, @unchecked Sendable {
  package static let storageKey = "recentSearches"

  private let defaults: UserDefaults

  public init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  public func load() -> [RecentSearch] {
    guard let data = defaults.data(forKey: Self.storageKey) else { return [] }
    return (try? JSONDecoder().decode([RecentSearch].self, from: data)) ?? []
  }

  public func save(_ searches: [RecentSearch]) {
    guard let data = try? JSONEncoder().encode(searches) else { return }
    defaults.set(data, forKey: Self.storageKey)
  }
}
