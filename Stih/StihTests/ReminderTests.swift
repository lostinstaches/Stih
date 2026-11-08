import Foundation
import Testing

@testable import Stih

@Suite
struct ReminderTests {
  @Test(arguments: [
    Schedule(now: 1_800_000_000, day: 15),
    Schedule(now: 1_800_050_000, day: 16),
  ])
  func `the reminder goes to the next morning with a poem due, with the most overdue poem's first line`(schedule: Schedule) throws {
    // given
    let poems = [
      try Self.makePoem(id: 0, text: "Some say the world will end in fire", mastery: .new, due: 9_505),
      try Self.makePoem(id: 1, text: "Hope is the thing with feathers", mastery: .new, due: 9_500),
      try Self.makePoem(id: 2, text: "Nature’s first green is gold", mastery: .new, due: 9_530),
    ]

    // when
    let notification = poems.reminderNotification(
      at: .morning,
      now: Date(timeIntervalSince1970: schedule.now),
      calendar: Day.utc,
      perDay: PoemsPerDay.standard
    )

    // then
    #expect(notification?.date == DateComponents(year: 2027, month: 1, day: schedule.day, hour: 8, minute: 30))
    #expect(notification?.body == "Hope is the thing with feathers")
  }

  @Test
  func `with nothing due, the reminder waits for the next due date`() throws {
    // given
    let poems = [
      try Self.makePoem(id: 0, text: "Some say the world will end in fire", mastery: .new, due: 9_520),
      try Self.makePoem(id: 1, text: "Hope is the thing with feathers", mastery: .new, due: 9_513),
    ]

    // when
    let notification = poems.reminderNotification(
      at: .bedtime,
      now: Date(timeIntervalSince1970: 1_800_000_000),
      calendar: Day.utc,
      perDay: PoemsPerDay.standard
    )

    // then
    #expect(notification == ReminderNotification(date: DateComponents(year: 2027, month: 1, day: 18, hour: 22, minute: 0), body: "Hope is the thing with feathers"))
  }
}

// MARK: - Helpers

extension ReminderTests {
  struct Schedule: Sendable, CustomTestStringConvertible {
    let now: TimeInterval
    let day: Int

    var testDescription: String {
      "now \(Int(self.now)) → day \(self.day)"
    }
  }

  static func makePoem(id: Int, text: String, mastery: Mastery, due: Int) throws -> Poem {
    try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(id)),
        title: nil,
        author: nil,
        text: text,
        createdAt: Date(timeIntervalSince1970: 0),
        progress: Poem.Progress(mastery: mastery, level: .few, due: Day(rawValue: due), lastRevisit: nil, misses: [:])
      )
    )
  }
}
