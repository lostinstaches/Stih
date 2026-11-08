import ComposableArchitecture
import Foundation
import Testing

@testable import Stih

@MainActor
@Suite
struct StudioFeatureTests {
  @Test
  func `saving adds the new poem, due today, after the existing ones and hands it to the parent`() async throws {
    // given
    let existingPoem = try #require(
      Poem(id: Poem.ID(rawValue: UUID(9)), title: "Hope", author: nil, text: "Hope", createdAt: Date(timeIntervalSince1970: 0), progress: .new(due: Day(rawValue: 0)))
    )
    let savedPoem = try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(0)),
        title: "Fire and Ice",
        author: "Robert Frost",
        text: "Some say the world will end in fire",
        createdAt: Date(timeIntervalSince1970: 1_800_000_000),
        progress: .new(due: Day(rawValue: 9_510))
      )
    )
    let store = Self.makeStore(title: "Fire and Ice", author: "Robert Frost", text: "Some say the world will end in fire")
    store.state.$poems.withLock { $0 = [existingPoem] }

    // when / then
    await store.send(.view(.didTapSaveAndStart)) {
      $0.$poems.withLock { $0 = [existingPoem, savedPoem] }
    }
    await store.receive(.delegate(.didSaveAndStart(savedPoem)))
  }
}

// MARK: - Helpers

extension StudioFeatureTests {
  static func makeStore(title: String, author: String, text: String) -> TestStoreOf<StudioFeature> {
    TestStore(
      initialState: {
        var state = StudioFeature.State(canStart: true)
        state.poemTitle = title
        state.poemAuthor = author
        state.poemText = text
        return state
      }()
    ) {
      StudioFeature()
    } withDependencies: {
      $0.calendar = Day.utc
      $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
      $0.defaultFileStorage = .inMemory
      $0.uuid = .incrementing
    }
  }
}
