import Foundation
import Testing

@testable import Stih

@Suite
struct HiddenWordsTests {
  @Test
  func `few hides the line openings of Dickinson's first stanza`() throws {
    // given
    let poem = try Self.makePoem(text: Self.dickinsonFirstStanza, misses: [:])
    var generator = ZeroGenerator()

    // when
    let hidden = poem.hiddenWords(at: .few, using: &generator)

    // then
    #expect(hidden == [.init(line: 0, index: 0), .init(line: 1, index: 0), .init(line: 2, index: 0), .init(line: 3, index: 0)])
  }

  @Test
  func `a missed word is hidden first and few never hides its neighbours`() throws {
    // given
    let poem = try Self.makePoem(text: "Alpha beta gamma delta", misses: [.init(line: 0, index: 1): 4])
    var generator = ZeroGenerator()

    // when
    let hidden = poem.hiddenWords(at: .few, using: &generator)

    // then
    #expect(hidden == [.init(line: 0, index: 1), .init(line: 0, index: 3)])
  }

  @Test
  func `all hides every word but never a dash`() throws {
    // given
    let poem = try Self.makePoem(text: "Burning — turning", misses: [:])
    var generator = ZeroGenerator()

    // when
    let hidden = poem.hiddenWords(at: .all, using: &generator)

    // then
    #expect(hidden == [.init(line: 0, index: 0), .init(line: 0, index: 2)])
  }
}

// MARK: - Helpers

extension HiddenWordsTests {
  static let dickinsonFirstStanza = """
    Hope is the thing with feathers
    That perches in the soul,
    And sings the tune without the words,
    And never stops at all,
    """

  static func makePoem(text: String, misses: [Poem.Word.ID: Double]) throws -> Poem {
    try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(0)),
        title: nil,
        author: nil,
        text: text,
        createdAt: Date(timeIntervalSince1970: 0),
        progress: Poem.Progress(mastery: .new, level: .few, due: Day(rawValue: 0), lastRevisit: nil, misses: misses)
      )
    )
  }
}

struct ZeroGenerator: RandomNumberGenerator {
  mutating func next() -> UInt64 {
    0
  }
}
