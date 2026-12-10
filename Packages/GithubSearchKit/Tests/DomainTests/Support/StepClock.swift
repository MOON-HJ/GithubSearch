import Foundation

final class StepClock {
  private var current: Date

  init(start: Date = Date(timeIntervalSince1970: 1_000_000)) {
    current = start
  }

  func now() -> Date {
    defer { current = current.addingTimeInterval(60) }
    return current
  }
}
