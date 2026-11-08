import ComposableArchitecture
import Foundation
import Testing

@testable import Stih

@Suite
struct PoemStorageTests {
  @Test
  func `a library saved before progress existed decodes as new poems due today`() throws {
    // given
    let data = Data(Self.shippedLibrary.utf8)

    // when
    let poems = try PoemLibraryFile.poems(from: data, today: Day(rawValue: 9_510))

    // then
    let poem = try #require(poems.first)
    #expect(poems.count == 1)
    #expect(poem.id.rawValue.uuidString == "D1918C05-80CE-43A3-A9F9-67F6F962B8CA")
    #expect(poem.title == "Hope is the thing with feathers")
    #expect(poem.author == "Emily Dickinson")
    #expect(poem.text == "Hope is the thing with feathers\nThat perches in the soul,")
    #expect(poem.createdAt == Date(timeIntervalSinceReferenceDate: 815763050.003436))
    #expect(poem.progress == .new(due: Day(rawValue: 9_510)))
  }

  @Test
  func `a saved library reads back unchanged, progress and misses included`() throws {
    // given
    var poems = try PoemLibraryFile.poems(from: Data(Self.shippedLibrary.utf8), today: Day(rawValue: 9_510))
    poems[0].progress = Poem.Progress(
      mastery: .threeQuarters,
      level: .more,
      due: Day(rawValue: 9_531),
      lastRevisit: .init(day: Day(rawValue: 9_510), wasDue: false),
      misses: [Poem.Word.ID(line: 1, index: 4): 1.5]
    )

    // when
    let data = try PoemLibraryFile.data(from: poems)

    // then
    #expect(try PoemLibraryFile.poems(from: data, today: Day(rawValue: 0)) == poems)
    #expect(String(decoding: data, as: UTF8.self).contains(#""version" : 2"#))
  }

  @Test
  func `an unreadable library is copied aside before it can be overwritten`() throws {
    // given
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    let url = directory.appending(path: "poems.json")
    let data = Data(#"{"version": 3, "poems": []}"#.utf8)
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    // when
    #expect(throws: (any Error).self) {
      try PoemLibraryFile.poems(from: data, storedAt: url, today: Day(rawValue: 0), now: now)
    }

    // then
    let backup = directory.appending(path: "poems-unreadable-1800000000.json")
    #expect(try Data(contentsOf: backup) == data)
  }
}

// MARK: - Helpers

extension PoemStorageTests {
  static let shippedLibrary = """
    [
      {
        "author" : "Emily Dickinson",
        "creationDate" : 815763050.003436,
        "id" : "D1918C05-80CE-43A3-A9F9-67F6F962B8CA",
        "poemText" : "Hope is the thing with feathers\\nThat perches in the soul,",
        "title" : "Hope is the thing with feathers"
      }
    ]
    """
}
