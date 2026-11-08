import ComposableArchitecture
import Foundation
import Testing

@testable import Stih

@MainActor
@Suite
struct RevisitFeatureTests {
  @Test
  func `recall stays locked until playing passes the last line`() async throws {
    // given
    let clock = TestClock()
    let store = try Self.makeStore(text: "One\nTwo", clock: clock)

    // when / then
    await store.send(.view(.didTapRecall(.knewIt)))
    await store.send(.view(.didTapPlay)) {
      $0.playback = .playing
    }
    await clock.advance(by: .seconds(2))
    await store.receive(\.handleTick) {
      $0.cursor = 1
    }
    await clock.advance(by: .seconds(2))
    await store.receive(\.handleTick) {
      $0.cursor = 2
      $0.stage = .checking
      $0.playback = .paused
    }
    await clock.run()
  }

  @Test
  func `an answer is saved the moment it is tapped and the screen closes after the undo window`() async throws {
    // given
    let clock = TestClock()
    let store = try Self.makeStore(text: HiddenWordsTests.dickinsonFirstStanza, clock: clock)
    store.exhaustivity = .off
    await store.send(.view(.didTapReveal)) {
      $0.isRevealed = true
      $0.stage = .checking
    }

    // when
    await store.send(.view(.didTapRecall(.forgot)))

    // then
    #expect(store.state.poems[0].progress.lastRevisit?.day == Day(rawValue: 9_510))
    #expect(store.state.poems[0].progress.due == Day(rawValue: 9_511))
    await clock.advance(by: .seconds(4))
    await store.receive(.delegate(.didFinish))
  }

  @Test
  func `going back after answering finishes at once and keeps the answer`() async throws {
    // given
    let clock = TestClock()
    let store = try Self.makeStore(text: HiddenWordsTests.dickinsonFirstStanza, clock: clock)
    store.exhaustivity = .off
    await store.send(.view(.didTapReveal))
    await store.send(.view(.didTapRecall(.almost)))

    // when
    await store.send(.view(.didTapBack))

    // then
    await store.receive(.delegate(.didFinish))
    #expect(store.state.poems[0].progress.due == Day(rawValue: 9_511))
  }

  @Test
  func `undo inside the window keeps the poem as it was`() async throws {
    // given
    let clock = TestClock()
    let store = try Self.makeStore(text: HiddenWordsTests.dickinsonFirstStanza, clock: clock)
    store.exhaustivity = .off
    await store.send(.view(.didTapReveal))
    await store.send(.view(.didTapRecall(.forgot)))

    // when
    await store.send(.view(.didTapUndo)) {
      $0.stage = .checking
    }
    await clock.run()

    // then
    #expect(store.state.poems[0].progress == .new(due: Day(rawValue: 0)))
  }

  @Test
  func `opening a heavy hidden word turns knew it into almost`() async throws {
    // given
    let clock = TestClock()
    let store = try Self.makeStore(text: HiddenWordsTests.dickinsonFirstStanza, clock: clock)
    store.exhaustivity = .off
    await store.send(.view(.didTapHiddenWord(Poem.Word.ID(line: 0, index: 0))))
    await store.send(.view(.didTapReveal))

    // when
    await store.send(.view(.didTapRecall(.knewIt)))

    // then
    guard case .answered(let answer) = store.state.stage else {
      Issue.record("Expected an answer")
      return
    }
    #expect(answer.verdict == .countedAsAlmost(.openedWords(1)))
    await clock.run()
  }

  @Test
  func `changing the level after recall unlocks restarts from the first line and locks recall again`() async throws {
    // given
    let clock = TestClock()
    let store = try Self.makeStore(text: "One\nTwo", clock: clock)
    let one = Poem.Word.ID(line: 0, index: 0)
    await store.send(.view(.didTapHiddenWord(one))) {
      $0.opened = [one]
    }
    await store.send(.view(.didTapPlay)) {
      $0.playback = .playing
    }
    await clock.advance(by: .seconds(4))
    await store.receive(\.handleTick) {
      $0.cursor = 1
    }
    await store.receive(\.handleTick) {
      $0.cursor = 2
      $0.stage = .checking
      $0.playback = .paused
    }

    // when
    await store.send(.view(.didSelectLevel(.more))) {
      $0.level = .more
      $0.opened = []
      $0.cursor = 0
      $0.stage = .reciting
    }

    // then
    await store.send(.view(.didTapRecall(.knewIt)))
  }
}

// MARK: - Helpers

extension RevisitFeatureTests {
  static func makeStore(text: String, clock: TestClock<Duration>) throws -> TestStoreOf<RevisitFeature> {
    let poem = try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(0)),
        title: nil,
        author: nil,
        text: text,
        createdAt: Date(timeIntervalSince1970: 0),
        progress: .new(due: Day(rawValue: 0))
      )
    )
    return withDependencies {
      $0.defaultFileStorage = .inMemory
      $0.withRandomNumberGenerator = WithRandomNumberGenerator(ZeroGenerator())
    } operation: {
      let state = RevisitFeature.State(poem: poem, number: 1)
      state.$poems.withLock { $0 = [poem] }
      return TestStore(initialState: state) {
        RevisitFeature()
      } withDependencies: {
        $0.calendar = Day.utc
        $0.continuousClock = clock
        $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
        $0.defaultFileStorage = .inMemory
        $0.withRandomNumberGenerator = WithRandomNumberGenerator(ZeroGenerator())
      }
    }
  }
}
