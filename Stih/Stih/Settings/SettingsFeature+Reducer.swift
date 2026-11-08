//
//  SettingsFeature+Reducer.swift
//  Stih
//

import ComposableArchitecture
import Foundation

@Reducer
struct SettingsFeature {
  @Dependency(\.calendar) var calendar
  @Dependency(\.date.now) var now
  @Dependency(\.notificationService) var notificationService
  @Dependency(\.openURL) var openURL

  // MARK: - State

  @ObservableState
  struct State: Equatable {
    @Shared(.poems) var poems
    @Shared(.poemsPerDay) var poemsPerDay
    @Shared(.reminder) var reminder
    var reminderRow: ReminderRow
    @Presents var destination: Destination.State?

    init() {
      self.reminderRow = .collapsed
    }

    enum ReminderRow: Equatable {
      case collapsed
      case expanded
      case notificationsOff
    }
  }

  // MARK: - Destination

  @Reducer
  enum Destination {
    case alert(AlertState<Alert>)
    @ReducerCaseIgnored
    case howItWorks
    @ReducerCaseIgnored
    case privacy

    enum Alert: Equatable {
      case didConfirmReset
    }
  }

  // MARK: - Action

  enum Action: ViewAction, Equatable {
    case view(View)
    case delegate(Delegate)
    case destination(PresentationAction<Destination.Action>)
    case handleReminderAuthorized(ReminderTime)
    case handleReminderDenied

    enum View: Equatable {
      case didDismissSheet
      case didTapDone
      case didTapFeedback
      case didTapFewer
      case didTapHowItWorks
      case didTapMore
      case didTapOpenSettings
      case didTapPrivacy
      case didTapReminder
      case didTapReset
      case didTapTurnOffReminder
      case didSelectReminder(ReminderTime)
    }

    enum Delegate: Equatable {
      case didClose
    }
  }

  // MARK: - Reducer

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .view(.didDismissSheet):
        state.destination = nil
        return .none

      case .view(.didTapDone):
        return .send(.delegate(.didClose))

      case .view(.didTapFeedback):
        return .run { [openURL = self.openURL] _ in
          guard let url = URL(string: "mailto:lostinstaches@gmail.com?subject=Stih") else { return }
          await openURL(url)
        }

      case .view(.didTapFewer):
        guard let fewer = state.poemsPerDay.fewer else { return .none }
        state.$poemsPerDay.withLock { $0 = fewer }
        return .none

      case .view(.didTapHowItWorks):
        state.destination = .howItWorks
        return .none

      case .view(.didTapMore):
        guard let more = state.poemsPerDay.more else { return .none }
        state.$poemsPerDay.withLock { $0 = more }
        return .none

      case .view(.didTapOpenSettings):
        return .run { [notificationService = self.notificationService] _ in
          await notificationService.openSettings()
        }

      case .view(.didTapPrivacy):
        state.destination = .privacy
        return .none

      case .view(.didTapReminder):
        state.reminderRow = state.reminderRow == .collapsed ? .expanded : .collapsed
        return .none

      case .view(.didTapReset):
        state.destination = .alert(.reset)
        return .none

      case .view(.didTapTurnOffReminder):
        state.$reminder.withLock { $0 = nil }
        return .none

      case .view(.didSelectReminder(let time)):
        return .run { [notificationService = self.notificationService] send in
          await send(notificationService.requestAuthorization() ? .handleReminderAuthorized(time) : .handleReminderDenied)
        }

      case .handleReminderAuthorized(let time):
        state.$reminder.withLock { $0 = time }
        state.reminderRow = .expanded
        return .none

      case .handleReminderDenied:
        state.reminderRow = .notificationsOff
        return .none

      case .destination(.presented(.alert(.didConfirmReset))):
        let today = Day(self.now, calendar: self.calendar)
        state.$poems.withLock { poems in
          for id in poems.ids {
            poems[id: id]?.progress = .new(due: today)
          }
        }
        return .none

      case .destination, .delegate:
        return .none
      }
    }
    .ifLet(\.$destination, action: \.destination)
  }
}

extension SettingsFeature.Destination.State: Equatable {}
extension SettingsFeature.Destination.Action: Equatable {}

extension AlertState where Action == SettingsFeature.Destination.Alert {
  static let reset = AlertState {
    TextState("Reset all progress?")
  } actions: {
    ButtonState(role: .destructive, action: .didConfirmReset) {
      TextState("Reset")
    }
    ButtonState(role: .cancel) {
      TextState("Cancel")
    }
  } message: {
    TextState("Every poem goes back to new and comes back today. Your poems stay.")
  }
}
