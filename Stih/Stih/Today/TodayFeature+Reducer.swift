//
//  TodayFeature+Reducer.swift
//  Stih
//

import ComposableArchitecture
import Foundation

@Reducer
struct TodayFeature {
  @Dependency(\.calendar) var calendar
  @Dependency(\.date.now) var now

  // MARK: - State

  @ObservableState
  struct State: Equatable {
    @Shared(.poems) var poems
    @SharedReader(.poemsPerDay) var poemsPerDay
    var today: Day
    var isUnreadableNoticeShown: Bool
    @Presents var alert: AlertState<Action.Alert>?

    init() {
      @Dependency(\.calendar) var calendar
      @Dependency(\.date.now) var now
      @SharedReader(.poems) var library
      self.today = Day(now, calendar: calendar)
      self.isUnreadableNoticeShown = $library.loadError != nil
    }
  }

  // MARK: - Action

  enum Action: ViewAction, Equatable {
    case view(View)
    case delegate(Delegate)
    case alert(PresentationAction<Alert>)

    enum View: Equatable {
      case onAppear
      case didAcknowledgeUnreadableNotice
      case didTapAdd
      case didTapDelete(Poem.ID)
      case didTapPoem(Poem.ID)
      case didTapRevisit
      case didTapSettings
    }

    enum Delegate: Equatable {
      case didTapAdd
      case didTapSettings
      case didSelectPoem(Poem.ID)
    }

    enum Alert: Equatable {
      case didConfirmDelete(Poem.ID)
    }
  }

  // MARK: - Reducer

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .view(.onAppear):
        state.today = Day(self.now, calendar: self.calendar)
        return .none

      case .view(.didAcknowledgeUnreadableNotice):
        state.isUnreadableNoticeShown = false
        return .none

      case .view(.didTapAdd):
        return .send(.delegate(.didTapAdd))

      case .view(.didTapDelete(let id)):
        guard let poem = state.poems[id: id] else { return .none }
        state.alert = .delete(poem)
        return .none

      case .view(.didTapPoem(let id)):
        return .send(.delegate(.didSelectPoem(id)))

      case .view(.didTapRevisit):
        guard let poem = state.featuredPoem else { return .none }
        return .send(.delegate(.didSelectPoem(poem.id)))

      case .view(.didTapSettings):
        return .send(.delegate(.didTapSettings))

      case .alert(.presented(.didConfirmDelete(let id))):
        state.$poems.withLock { _ = $0.remove(id: id) }
        return .none

      case .alert, .delegate:
        return .none
      }
    }
    .ifLet(\.$alert, action: \.alert)
  }
}

extension AlertState where Action == TodayFeature.Action.Alert {
  static func delete(_ poem: Poem) -> Self {
    AlertState {
      TextState("Delete “\(poem.displayTitle)”?")
    } actions: {
      ButtonState(role: .destructive, action: .didConfirmDelete(poem.id)) {
        TextState("Delete")
      }
      ButtonState(role: .cancel) {
        TextState("Cancel")
      }
    } message: {
      TextState("Its progress goes too.")
    }
  }
}
