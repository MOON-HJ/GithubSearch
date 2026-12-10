import Foundation
import Domain

public final class UserDefaultsRecentSearchRepository: RecentSearchRepository {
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
