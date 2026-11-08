//
//  DailyQueue.swift
//  Stih
//

import Foundation

extension Collection where Element == Poem {
  func dailyQueue(today: Day, perDay: PoemsPerDay) -> [Poem] {
    let revisitedToday = self.count { $0.progress.lastRevisit == Poem.Progress.Revisit(day: today, wasDue: true) }
    return self
      .filter { $0.progress.due <= today }
      .enumerated()
      .sorted { lhs, rhs in
        let lhsFading = lhs.element.isFading(today: today)
        let rhsFading = rhs.element.isFading(today: today)
        if lhsFading != rhsFading { return lhsFading }
        if lhs.element.progress.due != rhs.element.progress.due { return lhs.element.progress.due < rhs.element.progress.due }
        return lhs.offset < rhs.offset
      }
      .prefix(Swift.max(0, perDay.rawValue - revisitedToday))
      .map(\.element)
  }

  func nextRevisit(after today: Day) -> Day? {
    self.map { Swift.max($0.progress.due, today.adding(days: 1)) }.min()
  }
}
