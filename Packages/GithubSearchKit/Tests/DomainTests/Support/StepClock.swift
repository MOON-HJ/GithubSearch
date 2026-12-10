import Foundation
import Synchronization

final class StepClock: Sendable {
  private let current: Mutex<Date>

  init(start: Date = Date(timeIntervalSince1970: 1_000_000)) {
    current = Mutex(start)
  }

  func now() -> Date {
    current.withLock { date in
      defer { date = date.addingTimeInterval(60) }
      return date
    }
  }
}
