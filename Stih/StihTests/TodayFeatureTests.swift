import ComposableArchitecture
import Foundation
@_spi(Internals) import Sharing
import Testing

@testable import Stih

@MainActor
@Suite
struct TodayFeatureTests {
  @Test
  func `deleting a poem asks first, then removes it with its progress`() async throws {
    // given
    let hope = try AppFlowTests.makePoem(id: 0, due: Day(rawValue: 9_510))
    let fire = try AppFlowTests.makePoem(id: 1, due: Day(rawValue: 9_520))
    let store = Self.makeStore()
    store.state.$poems.withLock { $0 = [hope, fire] }

    // when / then
    await store.send(.view(.didTapDelete(fire.id))) {
      $0.alert = .delete(fire)
    }
    await store.send(.alert(.presented(.didConfirmDelete(fire.id)))) {
      $0.alert = nil
      $0.$poems.withLock { $0 = [hope] }
    }
  }

  @Test
  func `an unreadable library shows a notice until it is acknowledged`() async throws {
    // given
    let library = URL.documentsDirectory.appending(path: "poems.json")
    let backup = URL.documentsDirectory.appending(path: "poems-unreadable-1800000000.json")
    defer { try? FileManager.default.removeItem(at: backup) }
    let store = TestStore(initialState: TodayFeature.State()) {
      TodayFeature()
    } withDependencies: {
      $0.calendar = Day.utc
      $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
      $0.defaultAppStorage = UserDefaults(suiteName: UUID().uuidString) ?? .standard
      $0.defaultFileStorage = .inMemory(fileSystem: LockIsolated([library: Data("not a library".utf8)]))
    }
    #expect(store.state.isUnreadableNoticeShown)

    // when / then
    await store.send(.view(.didAcknowledgeUnreadableNotice)) {
      $0.isUnreadableNoticeShown = false
    }
  }

  @Test
  func `when the daily count empties the queue, the next revisit is tomorrow`() async throws {
    // given
    let today = Day(rawValue: 9_510)
    let revisited = try (0..<3).map { id in
      var poem = try AppFlowTests.makePoem(id: id, due: today.adding(days: 3))
      poem.progress.lastRevisit = .init(day: today, wasDue: true)
      return poem
    }
    let waiting = try AppFlowTests.makePoem(id: 3, due: today)
    let store = Self.makeStore()

    // when
    store.state.$poems.withLock { $0 = IdentifiedArray(uniqueElements: revisited + [waiting]) }

    // then
    #expect(store.state.queue.isEmpty)
    #expect(store.state.nextReview == today.adding(days: 1))
  }
}

// MARK: - Helpers

extension TodayFeatureTests {
  static func makeStore() -> TestStoreOf<TodayFeature> {
    TestStore(initialState: TodayFeature.State()) {
      TodayFeature()
    } withDependencies: {
      $0.calendar = Day.utc
      $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
      $0.defaultAppStorage = UserDefaults(suiteName: UUID().uuidString) ?? .standard
      $0.defaultFileStorage = .inMemory
    }
  }
}
