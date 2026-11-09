import ComposableArchitecture
import Foundation
import Testing

@testable import Stih

@MainActor
@Suite
struct OnboardingFeatureTests {
  @Test
  func `starting adds the picked starters as new poems due today and never shows onboarding again`() async throws {
    // given
    let store = Self.makeStore(clock: TestClock())
    store.exhaustivity = .off
    await store.send(.view(.didTapStarter(UUID(1))))
    await store.send(.view(.didTapStarter(UUID(2))))

    // when
    await store.send(.view(.didTapStart))

    // then
    await store.receive(.delegate(.didFinish))
    #expect(store.state.poems.map(\.title) == ["Fire and Ice"])
    #expect(store.state.poems.map(\.progress) == [.new(due: Day(rawValue: 9_510))])
    #expect(store.state.hasSeenOnboarding)
  }

  @Test
  func `skipping adds no poems and never shows onboarding again`() async throws {
    // given
    let store = Self.makeStore(clock: TestClock())
    store.exhaustivity = .off

    // when
    await store.send(.view(.didTapSkip))

    // then
    await store.receive(.delegate(.didFinish))
    #expect(store.state.poems.isEmpty)
    #expect(store.state.hasSeenOnboarding)
  }

  @Test
  func `the next button first reveals the hidden word, then moves on by itself`() async throws {
    // given
    let clock = TestClock()
    let store = Self.makeStore(clock: clock)

    // when
    await store.send(.view(.didTapNext)) {
      $0.page = .why(.revealed)
    }

    // then
    await clock.advance(by: .seconds(1.1))
    await store.receive(.handleRevealSettled) {
      $0.page = .how
    }
  }

  @Test
  func `every bundled starter poem parses with all of its lines`() {
    // when
    let lineCounts = StarterPoem.all.map { $0.poem(createdAt: Date(timeIntervalSince1970: 0), today: Day(rawValue: 0))?.lines.count }

    // then
    #expect(lineCounts == [24, 31, 15, 12, 24])
    #expect(StarterPoem.all.filter(\.isPreselected).map(\.title) == ["К ***", "L'infinito", "Hope is the thing with feathers"])
  }
}

// MARK: - Helpers

extension OnboardingFeatureTests {
  static func makeStore(clock: TestClock<Duration>) -> TestStoreOf<OnboardingFeature> {
    TestStore(initialState: OnboardingFeature.State(starters: Self.starters)) {
      OnboardingFeature()
    } withDependencies: {
      $0.calendar = Day.utc
      $0.continuousClock = clock
      $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
      $0.defaultAppStorage = UserDefaults(suiteName: UUID().uuidString) ?? .standard
      $0.defaultFileStorage = .inMemory
    }
  }

  static let starters = [
    StarterPoem(id: UUID(1), title: "Hope", author: "Emily Dickinson", text: "Hope is the thing with feathers", isPreselected: true),
    StarterPoem(id: UUID(2), title: "Fire and Ice", author: "Robert Frost", text: "Some say the world will end in fire", isPreselected: false),
  ]
}
