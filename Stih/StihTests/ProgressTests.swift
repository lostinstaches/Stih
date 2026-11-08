import Foundation
import Testing

@testable import Stih

@Suite
struct ProgressTests {
  @Test(arguments: [
    KnewIt(from: .new, to: .quarter, days: 1, level: .few),
    KnewIt(from: .quarter, to: .half, days: 3, level: .more),
    KnewIt(from: .half, to: .threeQuarters, days: 7, level: .more),
    KnewIt(from: .threeQuarters, to: .byHeart, days: 21, level: .all),
    KnewIt(from: .byHeart, to: .byHeart, days: 60, level: .all),
  ])
  func `knew it climbs one mastery step and spaces the next review out`(step: KnewIt) throws {
    // given
    var poem = try Self.makePoem(mastery: step.from, level: .few, misses: [:])

    // when
    let verdict = poem.revisit(answer: .knewIt, level: .few, hidden: Self.openings, opened: [], today: Self.today)

    // then
    #expect(verdict == .knewIt(daysUntilNextReview: step.days))
    #expect(poem.progress.mastery == step.to)
    #expect(poem.progress.due == Self.today.adding(days: step.days))
    #expect(poem.progress.level == step.level)
  }

  @Test
  func `almost keeps mastery and the chosen level and comes back tomorrow`() throws {
    // given
    var poem = try Self.makePoem(mastery: .half, level: .more, misses: [:])

    // when
    let verdict = poem.revisit(answer: .almost, level: .all, hidden: Self.openings, opened: [], today: Self.today)

    // then
    #expect(verdict == .almost)
    #expect(poem.progress == Poem.Progress(mastery: .half, level: .all, due: Self.today.adding(days: 1), lastRevisit: .init(day: Self.today, wasDue: true), misses: [:]))
  }

  @Test
  func `forgot drops a mastery step, eases the level and comes back tomorrow`() throws {
    // given
    var poem = try Self.makePoem(mastery: .half, level: .more, misses: [:])

    // when
    let verdict = poem.revisit(answer: .forgot, level: .more, hidden: Self.openings, opened: [], today: Self.today)

    // then
    #expect(verdict == .forgot)
    #expect(poem.progress == Poem.Progress(mastery: .quarter, level: .few, due: Self.today.adding(days: 1), lastRevisit: .init(day: Self.today, wasDue: true), misses: [:]))
  }

  @Test
  func `knew it after opening a heavy word counts as almost and records the miss`() throws {
    // given
    var poem = try Self.makePoem(mastery: .half, level: .few, misses: [:])
    let hope = Poem.Word.ID(line: 0, index: 0)

    // when
    let verdict = poem.revisit(answer: .knewIt, level: .few, hidden: Self.openings, opened: [hope], today: Self.today)

    // then
    #expect(verdict == .countedAsAlmost(.openedWords(1)))
    #expect(poem.progress == Poem.Progress(mastery: .half, level: .few, due: Self.today.adding(days: 1), lastRevisit: .init(day: Self.today, wasDue: true), misses: [hope: 1]))
  }

  @Test
  func `knew it at an easier level than suggested counts as almost`() throws {
    // given
    var poem = try Self.makePoem(mastery: .half, level: .more, misses: [:])

    // when
    let verdict = poem.revisit(answer: .knewIt, level: .few, hidden: Self.openings, opened: [], today: Self.today)

    // then
    #expect(verdict == .countedAsAlmost(.easierLevel))
    #expect(poem.progress.mastery == .half)
    #expect(poem.progress.due == Self.today.adding(days: 1))
  }

  @Test(arguments: [Recall.knewIt, .almost])
  func `knew it or almost forgives half a miss on every hidden word not opened`(answer: Recall) throws {
    // given
    let hope = Poem.Word.ID(line: 0, index: 0)
    let that = Poem.Word.ID(line: 1, index: 0)
    var poem = try Self.makePoem(mastery: .new, level: .few, misses: [hope: 0.5, that: 1])

    // when
    _ = poem.revisit(answer: answer, level: .few, hidden: Self.openings, opened: [that], today: Self.today)

    // then
    #expect(poem.progress.misses == [that: 2])
  }

  @Test
  func `practising before the due date records the revisit as not due`() throws {
    // given
    var poem = try Self.makePoem(mastery: .half, level: .more, misses: [:])
    poem.progress.due = Self.today.adding(days: 5)

    // when
    _ = poem.revisit(answer: .almost, level: .more, hidden: Self.openings, opened: [], today: Self.today)

    // then
    #expect(poem.progress.lastRevisit == .init(day: Self.today, wasDue: false))
  }

  @Test
  func `a clean knew it forgives half a miss on every word recalled`() throws {
    // given
    let hope = Poem.Word.ID(line: 0, index: 0)
    let that = Poem.Word.ID(line: 1, index: 0)
    let thing = Poem.Word.ID(line: 0, index: 3)
    var poem = try Self.makePoem(mastery: .new, level: .few, misses: [hope: 0.5, that: 1, thing: 2])

    // when
    _ = poem.revisit(answer: .knewIt, level: .few, hidden: Self.openings, opened: [], today: Self.today)

    // then
    #expect(poem.progress.misses == [that: 0.5, thing: 2])
  }
}

// MARK: - Helpers

extension ProgressTests {
  struct KnewIt: Sendable, CustomTestStringConvertible {
    let from: Mastery
    let to: Mastery
    let days: Int
    let level: HidingLevel

    var testDescription: String {
      "\(self.from) → \(self.to)"
    }
  }

  static let today = Day(rawValue: 9_510)

  static let openings: Set<Poem.Word.ID> = [.init(line: 0, index: 0), .init(line: 1, index: 0), .init(line: 2, index: 0), .init(line: 3, index: 0)]

  static func makePoem(mastery: Mastery, level: HidingLevel, misses: [Poem.Word.ID: Double]) throws -> Poem {
    try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(0)),
        title: nil,
        author: nil,
        text: HiddenWordsTests.dickinsonFirstStanza,
        createdAt: Date(timeIntervalSince1970: 0),
        progress: Poem.Progress(mastery: mastery, level: level, due: Self.today, lastRevisit: nil, misses: misses)
      )
    )
  }
}
