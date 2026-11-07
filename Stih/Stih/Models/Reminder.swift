//
//  Reminder.swift
//  Stih
//

import Foundation

extension Collection where Element == Poem {
  func reminderBody(today: Day) -> String {
    let poem = self.min { lhs, rhs in
      let lhsFading = lhs.isFading(today: today)
      let rhsFading = rhs.isFading(today: today)
      return lhsFading != rhsFading ? lhsFading : lhs.progress.due < rhs.progress.due
    }
    return poem?.firstLine ?? "A few lines are waiting."
  }
}
