//
//  AppFlow+Reducer.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import Foundation

@Reducer
struct AppFlow {
  @Dependency(\.calendar) var calendar
  @Dependency(\.date.now) var now
  @Dependency(\.dayChangeService) var dayChangeService
  @Dependency(\.notificationService) var notificationService

  // MARK: - State

  @ObservableState
  struct State: Equatable {
    var today: TodayFeature.State
    var path: StackState<Path.State>
    @Presents var destination: Destination.State?
    @Shared(.hasSeenOnboarding) var hasSeenOnboarding
    @Shared(.hasSeenReminderPrompt) var hasSeenReminderPrompt
    @Shared(.reminder) var reminder

    init() {
      self.today = TodayFeature.State()
      self.path = StackState()
      if !self.hasSeenOnboarding, self.today.poems.isEmpty {
        self.destination = .onboarding(OnboardingFeature.State(starters: StarterPoem.all))
      }
    }
  }

  // MARK: - Path

  @Reducer
  enum Path {
    case revisit(RevisitFeature)
  }

  // MARK: - Destination

  @Reducer
  enum Destination {
    @ReducerCaseIgnored
    case howItWorks
    case onboarding(OnboardingFeature)
    case reminderPrompt(ReminderPromptFeature)
    case settings(SettingsFeature)
    case studio(StudioFeature)
  }

  // MARK: - Action

  enum Action: ViewAction {
    case view(View)
    case today(TodayFeature.Action)
    case path(StackActionOf<Path>)
    case destination(PresentationAction<Destination.Action>)
    case handleDayChange

    enum View {
      case didBecomeActive
    }
  }

  private enum CancelID {
    case dayChanges
  }

  // MARK: - Reducer

  var body: some ReducerOf<Self> {
    Scope(state: \.today, action: \.today) {
      TodayFeature()
    }
    Reduce { state, action in
      switch action {
      case .view(.didBecomeActive):
        state.today.today = Day(self.now, calendar: self.calendar)
        return .merge(
          self.rescheduleReminder(state),
          .run { [dayChangeService = self.dayChangeService] send in
            for await _ in dayChangeService.dayChanges() {
              await send(.handleDayChange)
            }
          }
          .cancellable(id: CancelID.dayChanges, cancelInFlight: true)
        )

      case .handleDayChange:
        state.today.today = Day(self.now, calendar: self.calendar)
        return self.rescheduleReminder(state)

      case .today(.alert(.presented(.didConfirmDelete))):
        return self.rescheduleReminder(state)

      case .today(.delegate(.didTapAdd)):
        state.destination = .studio(StudioFeature.State(canStart: true))
        return .none

      case .today(.delegate(.didSelectPoem(let id))):
        guard let poem = state.today.poems[id: id], let index = state.today.poems.index(id: id) else { return .none }
        state.path.append(.revisit(RevisitFeature.State(poem: poem, number: index + 1)))
        return .none

      case .today(.delegate(.didTapSettings)):
        state.destination = .settings(SettingsFeature.State())
        return .none

      case .destination(.presented(.settings(.delegate(.didTapHowItWorks)))):
        state.destination = .howItWorks
        return .none

      case .destination(.presented(.studio(.delegate(.didClose)))),
        .destination(.presented(.settings(.delegate(.didClose)))),
        .destination(.presented(.reminderPrompt(.delegate(.didFinish)))),
        .destination(.presented(.onboarding(.delegate(.didFinish)))):
        state.destination = nil
        return .none

      case .destination(.presented(.studio(.delegate(.didSaveAndStart(let poem))))):
        state.destination = nil
        state.path.append(.revisit(RevisitFeature.State(poem: poem, number: state.today.poems.count)))
        return .none

      case .path(.element(id: _, action: .revisit(.delegate(.didClose)))):
        state.path.removeAll()
        return .none

      case .path(.element(id: _, action: .revisit(.delegate(.didFinish)))):
        state.path.removeAll()
        if state.reminder == nil, !state.hasSeenReminderPrompt {
          state.$hasSeenReminderPrompt.withLock { $0 = true }
          state.destination = .reminderPrompt(ReminderPromptFeature.State())
        }
        return self.rescheduleReminder(state)

      case .today, .path, .destination:
        return .none
      }
    }
    .forEach(\.path, action: \.path)
    .ifLet(\.$destination, action: \.destination)
    .onChange(of: \.reminder) { _, reminder in
      Reduce { state, _ in
        if reminder != nil {
          state.$hasSeenReminderPrompt.withLock { $0 = true }
        }
        return self.rescheduleReminder(state)
      }
    }
  }

  // MARK: - Reminder

  private func rescheduleReminder(_ state: State) -> Effect<Action> {
    let notification = state.reminder.flatMap {
      state.today.poems.reminderNotification(at: $0, now: self.now, calendar: self.calendar, perDay: state.today.poemsPerDay)
    }
    return .run { [notificationService = self.notificationService] _ in
      if let notification {
        await notificationService.scheduleReminder(notification)
      } else {
        await notificationService.cancelReminder()
      }
    }
  }
}

extension AppFlow.Path.State: Equatable {}
extension AppFlow.Destination.State: Equatable {}
