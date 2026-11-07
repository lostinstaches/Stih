import ComposableArchitecture
import Foundation
import Testing

@testable import Stih

@MainActor
@Suite
struct SettingsFeatureTests {
  @Test
  func `resetting progress makes every poem new and due today, misses included`() async throws {
    // given
    let poem = try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(0)),
        title: nil,
        author: nil,
        text: "Hope is the thing with feathers",
        createdAt: Date(timeIntervalSince1970: 0),
        progress: Poem.Progress(
          mastery: .byHeart,
          level: .all,
          due: Day(rawValue: 9_570),
          lastRevisit: Day(rawValue: 9_500),
          misses: [Poem.Word.ID(line: 0, index: 3): 2]
        )
      )
    )
    let store = TestStore(initialState: SettingsFeature.State()) {
      SettingsFeature()
    } withDependencies: {
      $0.calendar = Day.utc
      $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
      $0.defaultAppStorage = UserDefaults(suiteName: UUID().uuidString) ?? .standard
      $0.defaultFileStorage = .inMemory
    }
    store.state.$poems.withLock { $0 = [poem] }

    // when
    await store.send(.view(.didTapReset)) {
      $0.destination = .alert(.reset)
    }
    await store.send(.destination(.presented(.alert(.didConfirmReset)))) {
      $0.destination = nil
      $0.$poems.withLock { $0[0].progress = .new(due: Day(rawValue: 9_510)) }
    }
  }
}
