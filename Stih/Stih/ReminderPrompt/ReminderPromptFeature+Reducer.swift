//
//  ReminderPromptFeature+Reducer.swift
//  Stih
//

import ComposableArchitecture
import Foundation

@Reducer
struct ReminderPromptFeature {
  @Dependency(\.notificationService) var notificationService

  // MARK: - State

  @ObservableState
  struct State: Equatable {
    @Shared(.reminder) var reminder
    var time: ReminderTime

    init() {
      self.time = .morning
    }
  }

  // MARK: - Action

  enum Action: ViewAction, Equatable {
    case view(View)
    case delegate(Delegate)
    case handleAuthorization(Bool)

    enum View: Equatable {
      case didTapNotNow
      case didTapRemind
      case didSelectTime(ReminderTime)
    }

    enum Delegate: Equatable {
      case didFinish
    }
  }

  // MARK: - Reducer

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .view(.didTapNotNow):
        return .send(.delegate(.didFinish))

      case .view(.didTapRemind):
        return .run { [notificationService = self.notificationService] send in
          await send(.handleAuthorization(notificationService.requestAuthorization()))
        }

      case .view(.didSelectTime(let time)):
        state.time = time
        return .none

      case .handleAuthorization(let isAuthorized):
        if isAuthorized {
          let time = state.time
          state.$reminder.withLock { $0 = time }
        }
        return .send(.delegate(.didFinish))

      case .delegate:
        return .none
      }
    }
  }
}
