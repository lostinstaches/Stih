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

  @Test
  func `playing advances a line every two seconds and stops on the last line`() async throws {
    // given
    let clock = TestClock()
    let store = try Self.makeStore(text: "One\nTwo\nThree", clock: clock)

    // when / then
    await store.send(.view(.didTapPlay)) {
      $0.playback = .playing
    }
    await clock.advance(by: .seconds(2))
    await store.receive(\.handleTick) {
      $0.cursor.move(to: 1)
    }
    await clock.advance(by: .seconds(2))
    await store.receive(\.handleTick) {
      $0.cursor.move(to: 2)
    }
    await clock.advance(by: .seconds(2))
    await store.receive(\.handleTick) {
      $0.playback = .paused
    }
    await clock.run()
  }

  @Test(arguments: [StoppingTap.restart, .previous])
  func `rewinding while playing pauses and stops the timer`(tap: StoppingTap) async throws {
    // given
    let clock = TestClock()
    let store = try Self.makeStore(text: "One\nTwo\nThree", clock: clock)
    await store.send(.view(.didTapPlay)) {
      $0.playback = .playing
    }
    await clock.advance(by: .seconds(2))
    await store.receive(\.handleTick) {
      $0.cursor.move(to: 1)
    }

    // when / then
    await store.send(tap.action) {
      $0.cursor.move(to: 0)
      $0.playback = .paused
    }
    await clock.run()
  }
}

// MARK: - Helpers

extension ChamberFeatureTests {
  enum StoppingTap: CaseIterable {
    case restart
    case previous

    var action: ChamberFeature.Action {
      switch self {
      case .restart: .view(.didTapRestart)
      case .previous: .view(.didTapPrevious)
      }
    }
  }

  static func makeStore(text: String, clock: TestClock<Duration>) throws -> TestStoreOf<ChamberFeature> {
    let poem = try #require(
      Poem(id: Poem.ID(rawValue: UUID(0)), title: nil, author: nil, text: text, createdAt: Date(timeIntervalSince1970: 0))
    )
    return TestStore(initialState: ChamberFeature.State(poem: poem)) {
      ChamberFeature()
    } withDependencies: {
      $0.continuousClock = clock
      $0.withRandomNumberGenerator = WithRandomNumberGenerator(ZeroGenerator())
    }
  }
}

private struct ZeroGenerator: RandomNumberGenerator {
  mutating func next() -> UInt64 {
    0
  }
}
