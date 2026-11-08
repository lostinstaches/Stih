//
//  HiddenWords.swift
//  Stih
//

import Foundation

extension Poem {
  func hiddenWords(at level: HidingLevel, using generator: inout some RandomNumberGenerator) -> Set<Word.ID> {
    let words = self.words.filter { $0.weight != .punctuation }
    let target = words.reduce(0) { $0 + $1.weight.rawValue } * level.coverage
    let ranked = words
      .map { word in (word: word, score: self.score(of: word), tieBreak: UInt64.random(in: .min ... .max, using: &generator)) }
      .sorted { $0.score != $1.score ? $0.score > $1.score : $0.tieBreak < $1.tieBreak }
      .map(\.word)

    var hidden: Set<Word.ID> = []
    var covered = 0.0
    for word in ranked where covered < target - Self.coverageTolerance {
      guard level != .few || !Self.hasHiddenNeighbour(word.id, in: hidden) else { continue }
      hidden.insert(word.id)
      covered += word.weight.rawValue
    }
    return hidden
  }

  private func score(of word: Word) -> Double {
    word.weight.rawValue * (1 + Self.personalWeightPerMiss * self.progress.misses[word.id, default: 0])
  }

  private static func hasHiddenNeighbour(_ id: Word.ID, in hidden: Set<Word.ID>) -> Bool {
    hidden.contains(Word.ID(line: id.line, index: id.index - 1)) || hidden.contains(Word.ID(line: id.line, index: id.index + 1))
  }

  private static let personalWeightPerMiss = 0.5
  private static let coverageTolerance = 1e-9
}
