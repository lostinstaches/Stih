import ComposableArchitecture
import Foundation
import Testing

@testable import Stih

@MainActor
@Suite
struct ChamberFeatureTests {
  @Test
  func `hidden words are picked per line, skipping each line's first word and short words`() throws {
    // given
    let poem = try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(0)),
        title: "Hope",
        author: nil,
        text: "Hope is the thing with feathers\nThat perches in the soul,",
        createdAt: Date(timeIntervalSince1970: 0)
      )
    )

    // when
    let state = withDependencies {
      $0.withRandomNumberGenerator = WithRandomNumberGenerator(ZeroGenerator())
    } operation: {
      ChamberFeature.State(poem: poem)
    }

    // then
    #expect(
      state.hiddenWordIDs == [
        Poem.Word.ID(line: 0, index: 3),
        Poem.Word.ID(line: 0, index: 4),
        Poem.Word.ID(line: 0, index: 5),
        Poem.Word.ID(line: 1, index: 1),
        Poem.Word.ID(line: 1, index: 4),
      ]
    )
  }
}

// MARK: - Helpers

private struct ZeroGenerator: RandomNumberGenerator {
  mutating func next() -> UInt64 {
    0
  }
}
