import Foundation
import Domain

public final class DefaultRecentSearchUseCase: RecentSearchUseCase {
  private static let maxCount = 10

  private let repository: RecentSearchRepository
  private let now: @Sendable () -> Date

  public init(repository: RecentSearchRepository, now: @escaping @Sendable () -> Date = { Date() }) {
    self.repository = repository
    self.now = now
  }

  public func recentSearches() -> [RecentSearch] {
    Array(repository.load().sorted { $0.searchedAt > $1.searchedAt }.prefix(Self.maxCount))
  }

  public func record(_ keyword: String) {
    let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return }
    var searches = recentSearches().filter { !$0.hasSameKeyword(as: trimmed) }
    searches.insert(RecentSearch(keyword: trimmed, searchedAt: now()), at: 0)
    repository.save(Array(searches.prefix(Self.maxCount)))
  }

  public func delete(_ search: RecentSearch) {
    repository.save(recentSearches().filter { !$0.hasSameKeyword(as: search.keyword) })
  }

  public func deleteAll() {
    repository.save([])
  }

  public func suggestions(for query: String) -> [RecentSearch] {
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return [] }
    return recentSearches().filter {
      $0.keyword.range(of: trimmed, options: [.caseInsensitive, .anchored]) != nil
    }
  }
}

private extension RecentSearch {
  func hasSameKeyword(as other: String) -> Bool {
    keyword.caseInsensitiveCompare(other) == .orderedSame
  }
}
