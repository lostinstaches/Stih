import ComposableArchitecture
import Foundation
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
    let store = TestStore(initialState: TodayFeature.State()) {
      TodayFeature()
    } withDependencies: {
      $0.calendar = Day.utc
      $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
      $0.defaultAppStorage = UserDefaults(suiteName: UUID().uuidString) ?? .standard
      $0.defaultFileStorage = .inMemory
    }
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
}
