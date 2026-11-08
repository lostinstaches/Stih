//
//  RevisitFeature+State.swift
//  Stih
//

import Foundation

extension RevisitFeature.State {
  enum Playback: Equatable {
    case paused
    case playing
  }

  enum Stage: Equatable {
    case reciting
    case checking
    case answered(Answer)
  }

  struct Answer: Equatable {
    let verdict: Verdict
    let previous: Poem
  }

  var isAnswered: Bool {
    guard case .answered = self.stage else { return false }
    return true
  }

  mutating func unlockRecall() {
    guard self.stage == .reciting else { return }
    self.stage = .checking
  }

  func isMasked(_ word: Poem.Word) -> Bool {
    !self.isRevealed && word.id.line >= self.cursor && self.hidden.contains(word.id) && !self.opened.contains(word.id)
  }

  var revealOrder: [Poem.Word.ID: Int] {
    Dictionary(
      uniqueKeysWithValues: self.poem.words.filter { self.hidden.contains($0.id) }.enumerated().map { ($0.element.id, $0.offset) }
    )
  }
}

extension Verdict {
  var summary: String {
    switch self {
    case .knewIt(let days): days == 1 ? "Knew it — back tomorrow" : "Knew it — back in \(days) days"
    case .almost: "Almost — back tomorrow"
    case .countedAsAlmost(.openedWords(let opened)): "Counted as almost — \(opened) \(opened == 1 ? "word" : "words") opened"
    case .countedAsAlmost(.easierLevel): "Counted as almost — easier level"
    case .forgot: "Forgot — back tomorrow"
    }
  }
}
