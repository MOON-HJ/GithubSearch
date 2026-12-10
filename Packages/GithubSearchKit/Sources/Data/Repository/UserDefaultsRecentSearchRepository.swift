import Foundation
import Domain

// UserDefaults는 스레드 안전하다고 문서화돼 있지만 SDK에 Sendable 표시가 없어 직접 보증함.
public final class UserDefaultsRecentSearchRepository: RecentSearchRepository, @unchecked Sendable {
  public static let defaultKey = "recentSearches"

  private let defaults: UserDefaults
  private let key: String

  public init(defaults: UserDefaults = .standard, key: String = UserDefaultsRecentSearchRepository.defaultKey) {
    self.defaults = defaults
    self.key = key
  }

  public func load() -> [RecentSearch] {
    guard let data = defaults.data(forKey: key) else { return [] }
    return (try? JSONDecoder().decode([RecentSearch].self, from: data)) ?? []
  }

  public func save(_ searches: [RecentSearch]) {
    guard let data = try? JSONEncoder().encode(searches) else { return }
    defaults.set(data, forKey: key)
  }
}
