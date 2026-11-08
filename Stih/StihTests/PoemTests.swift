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

  @Test
  func `words are weighted by where they sit: openings, rhyme-cued ends, small words`() throws {
    // given
    let text = """
      Hope is the thing with feathers
      That perches in the soul,

      And sweetest in the gale is heard;
      And sore must be the storm
      That could abash the little bird
      That kept so many warm.
      """

    // when
    let poem = try #require(Self.makePoem(title: "", author: "", text: text))

    // then
    #expect(poem.lines.map(\.stanza) == [0, 0, 1, 1, 1, 1])
    #expect(
      poem.lines.map { $0.words.map(\.weight) } == [
        [.stanzaOpening, .small, .small, .content, .small, .content],
        [.lineOpening, .content, .small, .small, .content],
        [.stanzaOpening, .content, .small, .small, .content, .small, .content],
        [.lineOpening, .content, .content, .content, .small, .content],
        [.lineOpening, .content, .content, .small, .content, .rhymeCued],
        [.lineOpening, .content, .small, .content, .rhymeCued],
      ]
    )
  }

  @Test
  func `dashes are not words: no weight, and the rhyme is taken from the word before them`() throws {
    // given
    let text = "The stars are burning —\n— and someone keeps them turning"

    // when
    let poem = try #require(Self.makePoem(title: "", author: "", text: text))

    // then
    #expect(
      poem.lines.map { $0.words.map(\.weight) } == [
        [.stanzaOpening, .content, .content, .content, .punctuation],
        [.punctuation, .lineOpening, .content, .content, .content, .rhymeCued],
      ]
    )
  }

  @Test
  func `a poem without blank lines opens a new stanza every four lines`() throws {
    // when
    let poem = try #require(Self.makePoem(title: "", author: "", text: "One\nTwo\nThree\nFour\nFive"))

    // then
    #expect(poem.lines.map(\.stanza) == [0, 0, 0, 0, 1])
    #expect(poem.lines.map { $0.words[0].weight } == [.stanzaOpening, .lineOpening, .lineOpening, .lineOpening, .stanzaOpening])
  }

  @Test(arguments: ["", "   ", "\n \n\t", "— …\n-"])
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
      createdAt: Date(timeIntervalSince1970: 0),
      progress: .new(due: Day(rawValue: 0))
    )
  }
}
