//
//  TodayFeature+State.swift
//  Stih
//

import Foundation

extension TodayFeature.State {
  var queue: [Poem] {
    self.poems.dailyQueue(today: self.today, perDay: self.poemsPerDay)
  }

  var featuredPoem: Poem? {
    self.queue.first
  }

  var collection: [Poem] {
    self.poems.filter { $0.id != self.featuredPoem?.id }
  }

  var nextReview: Day? {
    self.poems.map { max($0.progress.due, self.today.adding(days: 1)) }.min()
  }

  func number(of poem: Poem) -> Int {
    (self.poems.index(id: poem.id) ?? 0) + 1
  }
}
