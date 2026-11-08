//
//  Poem+Display.swift
//  Stih
//

import ComposableArchitecture
import Foundation

extension Poem {
  var displayTitle: String {
    self.title ?? self.firstLine
  }

  var firstLine: String {
    self.lines[0].text
  }

  func meta(number: Int) -> String {
    [String(format: "%02d", number), self.author?.uppercased()]
      .compactMap(\.self)
      .joined(separator: " · ")
  }

  var subtitleLine: String {
    let title = self.title.map(Self.comparable)
    return self.lines.first { Self.comparable($0.text) != title }?.text ?? self.firstLine
  }

  var openingLines: [Line] {
    Array(self.lines.prefix(2))
  }

  var teaserWordID: Word.ID? {
    self.openingLines.last?.words.last { $0.weight != .punctuation }?.id
  }

  private static func comparable(_ text: String) -> String {
    text.trimmingCharacters(in: .punctuationCharacters.union(.whitespaces)).lowercased()
  }

  var teaserAccessibilityLabel: String {
    self.openingLines
      .map { line in line.words.map { $0.id == self.teaserWordID ? "hidden word" : $0.text }.joined(separator: " ") }
      .joined(separator: ", ")
  }
}

extension IdentifiedArray where ID == Poem.ID, Element == Poem {
  func number(of id: Poem.ID) -> Int {
    (self.index(id: id) ?? 0) + 1
  }
}

extension Poem.Line {
  var text: String {
    self.words.map(\.text).joined(separator: " ")
  }
}
