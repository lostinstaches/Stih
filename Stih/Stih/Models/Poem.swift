//
//  Poem.swift
//  Stih
//
//  Created by Igor Katselenbogen on 30/12/24.
//

import Foundation

struct Poem: Equatable, Identifiable, Sendable {
  let id: ID
  let title: String?
  let author: String?
  let text: String
  let lines: [Line]
  let createdAt: Date
  var progress: Progress

  init?(id: ID, title: String?, author: String?, text: String, createdAt: Date, progress: Progress) {
    guard let lines = Self.lines(in: text) else { return nil }
    self.id = id
    self.title = title.flatMap(Self.nonBlank)
    self.author = author.flatMap(Self.nonBlank)
    self.text = text
    self.lines = lines
    self.createdAt = createdAt
    self.progress = progress
  }

  static func isValid(text: String) -> Bool {
    Self.lines(in: text) != nil
  }

  private static func lines(in text: String) -> [Line]? {
    let blocks = text
      .split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
      .map { $0.split(whereSeparator: \.isWhitespace) }
      .split(whereSeparator: \.isEmpty)
      .map(Array.init)
    guard let firstBlock = blocks.first else { return nil }
    let stanzas = blocks.count > 1
      ? blocks
      : stride(from: 0, to: firstBlock.count, by: Self.linesPerImplicitStanza).map {
        Array(firstBlock[$0..<min($0 + Self.linesPerImplicitStanza, firstBlock.count)])
      }

    var lines: [Line] = []
    for (stanzaIndex, stanza) in stanzas.enumerated() {
      var earlierLineEnds: [String] = []
      for (lineInStanza, words) in stanza.enumerated() {
        let lineIndex = lines.count
        let wordIndices = words.indices.filter { Self.isWord(words[$0]) }
        let lineEnd = wordIndices.last.map { Self.bare(words[$0]) }
        let words = words.enumerated().map { wordIndex, word in
          Word(
            id: Word.ID(line: lineIndex, index: wordIndex),
            text: String(word),
            weight: Self.isWord(word)
              ? Self.weight(
                of: Self.bare(word),
                isFirst: wordIndex == wordIndices.first,
                isLast: wordIndex == wordIndices.last,
                opensStanza: lineInStanza == 0,
                earlierLineEnds: earlierLineEnds
              )
              : .punctuation
          )
        }
        lines.append(Line(id: lineIndex, stanza: stanzaIndex, words: words))
        if let lineEnd {
          earlierLineEnds.append(lineEnd)
        }
      }
    }
    guard lines.contains(where: { $0.words.contains { $0.weight != .punctuation } }) else { return nil }
    return lines
  }

  private static func weight(
    of bare: String,
    isFirst: Bool,
    isLast: Bool,
    opensStanza: Bool,
    earlierLineEnds: [String]
  ) -> Word.Weight {
    if isFirst {
      return opensStanza ? .stanzaOpening : .lineOpening
    }
    if isLast, earlierLineEnds.contains(where: { Self.rhymes(bare, $0) }) {
      return .rhymeCued
    }
    if Self.smallWords.contains(bare) {
      return .small
    }
    return .content
  }

  private static func rhymes(_ word: String, _ other: String) -> Bool {
    word.count >= Self.rhymeLength && other.count >= Self.rhymeLength && word.suffix(Self.rhymeLength) == other.suffix(Self.rhymeLength)
  }

  private static func isWord(_ token: Substring) -> Bool {
    token.contains { $0.isLetter || $0.isNumber }
  }

  private static func bare(_ word: Substring) -> String {
    String(word.lowercased().filter(\.isLetter))
  }

  private static func nonBlank(_ string: String) -> String? {
    let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
  }

  private static let linesPerImplicitStanza = 4
  private static let rhymeLength = 2
  private static let smallWords: Set<String> = [
    "a", "an", "the", "and", "or", "of", "to", "in", "on", "at", "by", "for", "with", "that", "is", "it", "so",
    "и", "в", "не", "на", "с", "что", "я", "мне", "как", "а", "но", "к", "по", "за", "из", "у", "о", "же", "ли", "бы", "то",
    "e", "il", "la", "lo", "i", "gli", "le", "di", "da", "con", "su", "per", "che", "mi", "ti", "si", "un", "una", "del", "della",
  ]
}

extension Poem {
  struct ID: Hashable, Sendable {
    let rawValue: UUID
  }

  struct Line: Equatable, Identifiable, Sendable {
    let id: Int
    let stanza: Int
    let words: [Word]
  }

  struct Word: Equatable, Identifiable, Sendable {
    let id: ID
    let text: String
    let weight: Weight

    struct ID: Hashable, Sendable {
      let line: Int
      let index: Int
    }

    enum Weight: Double, Sendable {
      case stanzaOpening = 1
      case lineOpening = 0.7
      case content = 0.5
      case rhymeCued = 0.3
      case small = 0.15
      case punctuation = 0
    }
  }

  var words: [Word] {
    self.lines.flatMap(\.words)
  }
}
