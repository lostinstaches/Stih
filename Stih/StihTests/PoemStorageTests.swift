import ComposableArchitecture
import Foundation
import Testing

@testable import Stih

@Suite
struct PoemStorageTests {
  @Test
  func `a library saved by the shipped app decodes`() throws {
    // given
    let data = Data(Self.shippedLibrary.utf8)

    // when
    let poems = try PoemLibraryFile.poems(from: data)

    // then
    let poem = try #require(poems.first)
    #expect(poems.count == 1)
    #expect(poem.id.rawValue.uuidString == "D1918C05-80CE-43A3-A9F9-67F6F962B8CA")
    #expect(poem.title == "Hope is the thing with feathers")
    #expect(poem.author == "Emily Dickinson")
    #expect(poem.text == "Hope is the thing with feathers\nThat perches in the soul,")
    #expect(poem.createdAt == Date(timeIntervalSinceReferenceDate: 815763050.003436))
  }

  @Test
  func `a saved library reads back unchanged`() throws {
    // given
    let poems = try Self.shippedPoems()

    // when
    let data = try PoemLibraryFile.data(from: poems)

    // then
    #expect(try PoemLibraryFile.poems(from: data) == poems)
    #expect(String(decoding: data, as: UTF8.self).contains(#""version" : 1"#))
  }

  @Test
  func `an unreadable library is copied aside before it can be overwritten`() throws {
    // given
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    let url = directory.appending(path: "poems.json")
    let data = Data(#"{"version": 2, "poems": []}"#.utf8)
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    // when
    #expect(throws: (any Error).self) {
      try PoemLibraryFile.poems(from: data, storedAt: url, now: now)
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

  static func shippedPoems() throws -> IdentifiedArrayOf<Poem> {
    try PoemLibraryFile.poems(from: Data(Self.shippedLibrary.utf8))
  }
}
