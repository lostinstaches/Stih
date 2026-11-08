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
          lastRevisit: .init(day: Day(rawValue: 9_500), wasDue: true),
          misses: [Poem.Word.ID(line: 0, index: 3): 2]
        )
      )
    )
    let store = Self.makeStore { _ in }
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

  @Test(arguments: [true, false])
  func `a reminder time is kept only when notifications are allowed, otherwise Settings says they are off`(isAllowed: Bool) async throws {
    // given
    let store = Self.makeStore {
      $0.notificationService.requestAuthorization = { isAllowed }
    }
    store.exhaustivity = .off

    // when
    await store.send(.view(.didSelectReminder(.lunch)))
    await store.finish()
    await store.skipReceivedActions()

    // then
    #expect(store.state.reminder == (isAllowed ? .lunch : nil))
    #expect(store.state.reminderRow == (isAllowed ? .expanded : .notificationsOff))
  }
}

// MARK: - Helpers

extension SettingsFeatureTests {
  static func makeStore(dependencies: (inout DependencyValues) -> Void) -> TestStoreOf<SettingsFeature> {
    TestStore(initialState: SettingsFeature.State()) {
      SettingsFeature()
    } withDependencies: {
      $0.calendar = Day.utc
      $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
      $0.defaultAppStorage = UserDefaults(suiteName: UUID().uuidString) ?? .standard
      $0.defaultFileStorage = .inMemory
      dependencies(&$0)
    }
  }
}
