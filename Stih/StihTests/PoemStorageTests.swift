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
    let poems = try JSONDecoder().decode([Poem].self, from: data)

    // then
    #expect(poems.map(\.id) == ["D1918C05-80CE-43A3-A9F9-67F6F962B8CA"])
    #expect(poems.map(\.title) == ["Hope is the thing with feathers"])
    #expect(poems.map(\.author) == ["Emily Dickinson"])
    #expect(poems.map(\.poemText) == ["Hope is the thing with feathers\nThat perches in the soul,"])
    #expect(poems.map(\.creationDate) == [Date(timeIntervalSinceReferenceDate: 815763050.003436)])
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
