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
    await store.send(.destination(.presented(.studio(.view(.didTapSaveAndStart)))))
    await store.skipReceivedActions()

    // then
    #expect(store.state.destination == nil)
    let revisit = try #require(store.state.path.last?.revisit)
    #expect(revisit.poem.title == "Fire and Ice")
  }

  @Test
  func `the reminder prompt follows the first finished revisit and never again`() async throws {
    // given
    let store = try Self.makeStore(draftTitle: "Fire and Ice", draftText: "Some say the world will end in fire")
    store.exhaustivity = .off
    await store.send(.destination(.presented(.studio(.view(.didTapSaveAndStart)))))
    await store.skipReceivedActions()
    let revisitID = try #require(store.state.path.ids.last)

    // when
    await store.send(.path(.element(id: revisitID, action: .revisit(.delegate(.didFinish)))))
    #expect(store.state.destination?.reminderPrompt != nil)
    await store.send(.destination(.presented(.reminderPrompt(.view(.didTapNotNow)))))
    await store.skipReceivedActions()
    await store.send(.today(.delegate(.didSelectPoem(Poem.ID(rawValue: UUID(0))))))
    let secondRevisitID = try #require(store.state.path.ids.last)
    await store.send(.path(.element(id: secondRevisitID, action: .revisit(.delegate(.didFinish)))))

    // then
    #expect(store.state.destination == nil)
    #expect(store.state.hasSeenReminderPrompt)
  }

  @Test
  func `the reminder prompt never appears once reminders were set and turned off`() async throws {
    // given
    let poem = try Self.makePoem(id: 0, due: Day(rawValue: 9_510))
    let store = Self.makeStore(poems: [poem], calendar: Day.utc, now: Date(timeIntervalSince1970: 1_800_000_000))
    store.exhaustivity = .off
    store.dependencies.notificationService.requestAuthorization = { true }
    await store.send(.today(.delegate(.didTapSettings)))
    await store.send(.destination(.presented(.settings(.view(.didSelectReminder(.morning))))))
    await store.receive(\.destination.presented.settings.handleReminderAuthorized)
    await store.send(.destination(.presented(.settings(.view(.didTapTurnOffReminder)))))
    await store.send(.destination(.presented(.settings(.view(.didTapDone)))))
    await store.skipReceivedActions()
    await store.send(.today(.delegate(.didSelectPoem(poem.id))))
    let revisitID = try #require(store.state.path.ids.last)

    // when
    await store.send(.path(.element(id: revisitID, action: .revisit(.delegate(.didFinish)))))

    // then
    #expect(store.state.destination == nil)
  }

  @Test
  func `finishing a revisit with a reminder set schedules the next one instead of prompting`() async throws {
    // given
    let hope = try Self.makePoem(id: 0, due: Day(rawValue: 9_510))
    let scheduled = LockIsolated<[ReminderNotification]>([])
    let store = Self.makeStore(poems: [hope], calendar: Day.utc, now: Date(timeIntervalSince1970: 1_800_000_000))
    store.exhaustivity = .off
    store.dependencies.notificationService.requestAuthorization = { true }
    store.dependencies.notificationService.scheduleReminder = { notification in scheduled.withValue { $0.append(notification) } }
    await store.send(.today(.delegate(.didTapSettings)))
    await store.send(.destination(.presented(.settings(.view(.didSelectReminder(.morning))))))
    await store.send(.destination(.presented(.settings(.view(.didTapDone)))))
    await store.skipReceivedActions()
    await store.send(.today(.delegate(.didSelectPoem(hope.id))))
    await store.send(.path(.element(id: try #require(store.state.path.ids.last), action: .revisit(.view(.didTapReveal)))))
    await store.send(.path(.element(id: try #require(store.state.path.ids.last), action: .revisit(.view(.didTapRecall(.almost))))))
    let revisitID = try #require(store.state.path.ids.last)

    // when
    await store.send(.path(.element(id: revisitID, action: .revisit(.delegate(.didFinish)))))
    await store.finish()

    // then
    #expect(store.state.destination == nil)
    #expect(scheduled.value.map(\.date.day) == [15, 16])
  }

  @Test
  func `becoming active on the next morning shows the poems due that day`() async throws {
    // given
    let losAngeles = try DayTests.calendar(timeZone: "America/Los_Angeles")
    let monday = Day(rawValue: 9_443)
    let poem = try Self.makePoem(id: 0, due: monday.adding(days: 1))
    let store = Self.makeStore(poems: [poem], calendar: losAngeles, now: Date(timeIntervalSince1970: 1_794_294_000))
    #expect(store.state.today.queue.isEmpty)

    // when
    store.dependencies.date.now = Date(timeIntervalSince1970: 1_794_328_200)
    await store.send(.view(.didBecomeActive)) {
      $0.today.today = monday.adding(days: 1)
    }

    // then
    #expect(store.state.today.queue == [poem])
  }
}

// MARK: - Helpers

extension AppFlowTests {
  static func makeStore(poems: [Poem], calendar: Calendar, now: Date) -> TestStoreOf<AppFlow> {
    let store = TestStore(initialState: AppFlow.State()) {
      AppFlow()
    } withDependencies: {
      $0.calendar = calendar
      $0.continuousClock = TestClock()
      $0.date.now = now
      $0.defaultAppStorage = UserDefaults(suiteName: UUID().uuidString) ?? .standard
      $0.defaultFileStorage = .inMemory
      $0.withRandomNumberGenerator = WithRandomNumberGenerator(ZeroGenerator())
    }
    store.state.today.$poems.withLock { $0 = IdentifiedArray(uniqueElements: poems) }
    return store
  }

  static func makePoem(id: Int, due: Day) throws -> Poem {
    try #require(
      Poem(
        id: Poem.ID(rawValue: UUID(id)),
        title: nil,
        author: nil,
        text: "Hope is the thing with feathers",
        createdAt: Date(timeIntervalSince1970: 0),
        progress: .new(due: due)
      )
    )
  }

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
        var studio = StudioFeature.State(canStart: true)
        studio.poemTitle = draftTitle
        studio.poemText = draftText
        studio.$poems.withLock { $0 = [existingPoem] }
        var state = AppFlow.State()
        state.destination = .studio(studio)
        return state
      }()
    ) {
      AppFlow()
    } withDependencies: {
      $0.calendar = Day.utc
      $0.date.now = Date(timeIntervalSince1970: 1_800_000_000)
      $0.defaultAppStorage = UserDefaults(suiteName: UUID().uuidString) ?? .standard
      $0.defaultFileStorage = .inMemory
      $0.uuid = .incrementing
      $0.withRandomNumberGenerator = WithRandomNumberGenerator(ZeroGenerator())
    }
  }
}
