import Foundation
import Testing

@testable import Stih

@Suite
struct DailyQueueTests {
  @Test
  func `fading poems come first, then the most overdue, up to the daily count`() throws {
    // given
    let poems = [
      try Self.makePoem(id: 0, mastery: .half, due: -1, lastRevisit: nil),
      try Self.makePoem(id: 1, mastery: .new, due: -3, lastRevisit: nil),
      try Self.makePoem(id: 2, mastery: .byHeart, due: -1, lastRevisit: nil),
      try Self.makePoem(id: 3, mastery: .new, due: 1, lastRevisit: nil),
      try Self.makePoem(id: 4, mastery: .new, due: 0, lastRevisit: nil),
    ]

    // when
    let queue = poems.dailyQueue(today: Self.today, perDay: PoemsPerDay.standard)

    // then
    #expect(queue.map(\.id.rawValue) == [UUID(2), UUID(1), UUID(0)])
  }

  @Test
  func `poems already revisited today use up the daily count`() throws {
    // given
    let poems = [
      try Self.makePoem(id: 0, mastery: .quarter, due: 1, lastRevisit: Poem.Progress.Revisit(day: Self.today, wasDue: true)),
      try Self.makePoem(id: 1, mastery: .quarter, due: 1, lastRevisit: Poem.Progress.Revisit(day: Self.today, wasDue: true)),
      try Self.makePoem(id: 2, mastery: .new, due: 0, lastRevisit: nil),
      try Self.makePoem(id: 3, mastery: .new, due: 0, lastRevisit: nil),
    ]

    // when
    let queue = poems.dailyQueue(today: Self.today, perDay: PoemsPerDay.standard)

    // then
    #expect(queue.map(\.id.rawValue) == [UUID(2)])
  }

  @Test
  func `practising a poem that was not due leaves the daily count alone`() throws {
    // given
    let poems = [
      try Self.makePoem(id: 0, mastery: .quarter, due: 1, lastRevisit: Poem.Progress.Revisit(day: Self.today, wasDue: false)),
      try Self.makePoem(id: 1, mastery: .new, due: 0, lastRevisit: nil),
      try Self.makePoem(id: 2, mastery: .new, due: 0, lastRevisit: nil),
      try Self.makePoem(id: 3, mastery: .new, due: 0, lastRevisit: nil),
    ]

    // when
    let queue = poems.dailyQueue(today: Self.today, perDay: PoemsPerDay.standard)

    // then
    #expect(queue.map(\.id.rawValue) == [UUID(1), UUID(2), UUID(3)])
  }
}

// MARK: - Helpers

extension DailyQueueTests {
  static let today = Day(rawValue: 9_510)

  static func makePoem(id: Int, mastery: Mastery, due: Int, lastRevisit: Poem.Progress.Revisit?) throws -> Poem {
    try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(id)),
        title: nil,
        author: nil,
        text: "Hope",
        createdAt: Date(timeIntervalSince1970: 0),
        progress: Poem.Progress(
          mastery: mastery,
          level: .few,
          due: Self.today.adding(days: due),
          lastRevisit: lastRevisit,
          misses: [:]
        )
      )
    )
  }
}
