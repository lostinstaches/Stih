//
//  StarterPoem.swift
//  Stih
//

import Foundation

struct StarterPoem: Decodable, Equatable, Identifiable, Sendable {
  let id: UUID
  let title: String
  let author: String
  let text: String
  let isPreselected: Bool

  func poem(createdAt: Date, today: Day) -> Poem? {
    Poem(id: Poem.ID(rawValue: self.id), title: self.title, author: self.author, text: self.text, createdAt: createdAt, progress: .new(due: today))
  }

  static let all: [StarterPoem] = {
    guard
      let url = Bundle.main.url(forResource: "StarterPoems", withExtension: "json"),
      let data = try? Data(contentsOf: url),
      let starters = try? JSONDecoder().decode([StarterPoem].self, from: data)
    else { return [] }
    return starters
  }()
}
