//
//  Progress.swift
//  Stih
//

import Foundation

enum Mastery: Int, Sendable {
  case new
  case quarter
  case half
  case threeQuarters
  case byHeart

  var promoted: Mastery {
    Mastery(rawValue: self.rawValue + 1) ?? self
  }

  var demoted: Mastery {
    Mastery(rawValue: self.rawValue - 1) ?? self
  }

  var daysUntilNextReviewWhenKnown: Int {
    switch self {
    case .new: 1
    case .quarter: 3
    case .half: 7
    case .threeQuarters: 21
    case .byHeart: 60
    }
  }

  var suggestedLevel: HidingLevel {
    switch self {
    case .new, .quarter: .few
    case .half, .threeQuarters: .more
    case .byHeart: .all
    }
  }
}

enum HidingLevel: Int, CaseIterable, Comparable, Sendable {
  case few = 1
  case more
  case all

  var coverage: Double {
    switch self {
    case .few: 0.25
    case .more: 0.5
    case .all: 1
    }
  }

  var easier: HidingLevel {
    HidingLevel(rawValue: self.rawValue - 1) ?? self
  }

  static func < (lhs: HidingLevel, rhs: HidingLevel) -> Bool {
    lhs.rawValue < rhs.rawValue
  }
}

enum Recall: Equatable, Sendable {
  case knewIt
  case almost
  case forgot
}

enum Verdict: Equatable, Sendable {
  case knewIt(daysUntilNextReview: Int)
  case almost
  case countedAsAlmost(Reason)
  case forgot

  enum Reason: Equatable, Sendable {
    case openedWords(Int)
    case easierLevel
  }
}

extension Poem {
  struct Progress: Equatable, Sendable {
    var mastery: Mastery
    var level: HidingLevel
    var due: Day
    var lastRevisit: Revisit?
    var misses: [Word.ID: Double]

    static func new(due: Day) -> Progress {
      Progress(mastery: .new, level: .few, due: due, lastRevisit: nil, misses: [:])
    }

    struct Revisit: Equatable, Sendable {
      let day: Day
      let wasDue: Bool
    }
  }

  func isFading(today: Day) -> Bool {
    self.progress.mastery == .byHeart && self.progress.due < today
  }

  func recallScore(hidden: Set<Word.ID>, opened: Set<Word.ID>) -> Double {
    let weights = Dictionary(uniqueKeysWithValues: self.words.map { ($0.id, $0.weight.rawValue) })
    let hiddenWeight = hidden.reduce(0) { $0 + (weights[$1] ?? 0) }
    let openedWeight = opened.intersection(hidden).reduce(0) { $0 + (weights[$1] ?? 0) }
    return hiddenWeight > 0 ? 1 - openedWeight / hiddenWeight : 1
  }

  mutating func revisit(answer: Recall, level: HidingLevel, hidden: Set<Word.ID>, opened: Set<Word.ID>, today: Day) -> Verdict {
    let isClean = self.recallScore(hidden: hidden, opened: opened) >= Self.cleanRecallScore
    let isAtSuggestedLevel = level >= self.progress.level
    let wasDue = self.progress.due <= today
    let verdict: Verdict
    switch answer {
    case .knewIt where isClean && isAtSuggestedLevel:
      let days = self.progress.mastery.daysUntilNextReviewWhenKnown
      self.progress.mastery = self.progress.mastery.promoted
      self.progress.level = max(level, self.progress.mastery.suggestedLevel)
      self.progress.due = today.adding(days: days)
      verdict = .knewIt(daysUntilNextReview: days)

    case .knewIt, .almost:
      self.progress.level = level
      self.progress.due = today.adding(days: 1)
      verdict = answer == .knewIt ? .countedAsAlmost(isClean ? .easierLevel : .openedWords(opened.intersection(hidden).count)) : .almost

    case .forgot:
      self.progress.mastery = self.progress.mastery.demoted
      self.progress.level = level.easier
      self.progress.due = today.adding(days: 1)
      verdict = .forgot
    }
    self.progress.lastRevisit = Progress.Revisit(day: today, wasDue: wasDue)
    for id in opened.intersection(hidden) {
      self.progress.misses[id, default: 0] += 1
    }
    if case .knewIt = verdict {
      for id in hidden.subtracting(opened) {
        let misses = max(0, self.progress.misses[id, default: 0] - Self.missForgivenPerCleanRecall)
        self.progress.misses[id] = misses > 0 ? misses : nil
      }
    }
    return verdict
  }

  private static let cleanRecallScore = 0.8
  private static let missForgivenPerCleanRecall = 0.5
}
