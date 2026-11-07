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

  init?(id: ID, title: String?, author: String?, text: String, createdAt: Date) {
    guard let lines = Self.lines(in: text) else { return nil }
    self.id = id
    self.title = title.flatMap(Self.nonBlank)
    self.author = author.flatMap(Self.nonBlank)
    self.text = text
    self.lines = lines
    self.createdAt = createdAt
  }

  static func isValid(text: String) -> Bool {
    Self.lines(in: text) != nil
  }

  private static func lines(in text: String) -> [Line]? {
    let lines: [Line] = text
      .split(whereSeparator: \.isNewline)
      .map { $0.split(whereSeparator: \.isWhitespace) }
      .filter { !$0.isEmpty }
      .enumerated()
      .map { lineIndex, words in
        Line(
          id: lineIndex,
          words: words.enumerated().map { wordIndex, word in
            Word(id: Word.ID(line: lineIndex, index: wordIndex), text: String(word))
          }
        )
      }
    return lines.isEmpty ? nil : lines
  }

  private static func nonBlank(_ string: String) -> String? {
    let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
  }
}

extension Poem {
  struct ID: Hashable, Sendable {
    let rawValue: UUID
  }

  struct Line: Equatable, Identifiable, Sendable {
    let id: Int
    let words: [Word]
  }

  struct Word: Equatable, Identifiable, Sendable {
    let id: ID
    let text: String

    struct ID: Hashable, Sendable {
      let line: Int
      let index: Int
    }
  }
}
