import Foundation
import Testing

@testable import Stih

@Suite
struct PoemTests {
  @Test
  func `text is parsed into lines of words, skipping blank lines and extra spaces`() throws {
    // given
    let text = "  Hope is  the thing\r\n\n\tThat perches,   in the soul!  \n   \n"

    // when
    let poem = try #require(Self.makePoem(title: "", author: "", text: text))

    // then
    #expect(poem.lines.map { $0.words.map(\.text) } == [["Hope", "is", "the", "thing"], ["That", "perches,", "in", "the", "soul!"]])
    #expect(poem.lines[1].words[1].id == Poem.Word.ID(line: 1, index: 1))
  }

  @Test
  func `blank title and author are stored as missing`() throws {
    // given
    let title = "   "
    let author = ""

    // when
    let poem = try #require(Self.makePoem(title: title, author: author, text: "Hope"))

    // then
    #expect(poem.title == nil)
    #expect(poem.author == nil)
  }

  @Test(arguments: ["", "   ", "\n \n\t"])
  func `text without words is not a poem`(text: String) {
    // when / then
    #expect(Self.makePoem(title: "Title", author: "Author", text: text) == nil)
    #expect(!Poem.isValid(text: text))
  }
}

// MARK: - Helpers

extension PoemTests {
  static func makePoem(title: String, author: String, text: String) -> Poem? {
    Poem(
      id: Poem.ID(rawValue: UUID(0)),
      title: title,
      author: author,
      text: text,
      createdAt: Date(timeIntervalSince1970: 0)
    )
  }
}
