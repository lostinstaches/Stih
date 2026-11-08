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
    self.poems.nextRevisit(after: self.today)
  }

  func number(of poem: Poem) -> Int {
    (self.poems.index(id: poem.id) ?? 0) + 1
  }
}
