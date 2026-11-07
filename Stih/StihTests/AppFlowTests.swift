import ComposableArchitecture
import Foundation
import Testing

@testable import Stih

@MainActor
@Suite
struct AppFlowTests {
  @Test
  func `save and start practising opens the poem that was just saved`() async throws {
    // given
    let store = try Self.makeStore(draftTitle: "Fire and Ice", draftText: "Some say the world will end in fire")
    store.exhaustivity = .off

    // when
    await store.send(.path(.element(id: 0, action: .studio(.view(.didTapSaveAndStart)))))
    await store.skipReceivedActions()

    // then
    let revisit = try #require(store.state.path.last?.revisit)
    #expect(revisit.poem.title == "Fire and Ice")
  }
}

// MARK: - Helpers

extension AppFlowTests {
  static func makeStore(draftTitle: String, draftText: String) throws -> TestStoreOf<AppFlow> {
    let existingPoem = try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(0)),
        title: "Hope",
        author: nil,
        text: "Hope is the thing with feathers",
        createdAt: Date(timeIntervalSince1970: 0),
        progress: .new(due: Day(rawValue: 0))
      )
    )
    return TestStore(
      initialState: {
        var studio = StudioFeature.State()
        studio.poemTitle = draftTitle
        studio.poemText = draftText
        studio.$poems.withLock { $0 = [existingPoem] }
        var state = AppFlow.State()
        state.path.append(.studio(studio))
        return state
      }()
    ) {
      AppFlow()
    } withDependencies: {
      $0.calendar = Day.utc
      $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
      $0.defaultFileStorage = .inMemory
      $0.uuid = .incrementing
      $0.withRandomNumberGenerator = WithRandomNumberGenerator(SystemRandomNumberGenerator())
    }
  }
}
