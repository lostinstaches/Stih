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
    @SharedReader(.poems) var poems
    @SharedReader(.poemsPerDay) var poemsPerDay
    var today: Day

    init() {
      @Dependency(\.calendar) var calendar
      @Dependency(\.date.now) var now
      self.today = Day(now, calendar: calendar)
    }
  }

  // MARK: - Action

  enum Action: ViewAction, Equatable {
    case view(View)
    case delegate(Delegate)

    enum View: Equatable {
      case onAppear
      case didTapAdd
      case didTapPoem(Poem.ID)
      case didTapRevisit
      case didTapSettings
    }

    enum Delegate: Equatable {
      case didTapAdd
      case didTapSettings
      case didSelectPoem(Poem.ID)
    }
  }

  // MARK: - Reducer

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .view(.onAppear):
        state.today = Day(self.now, calendar: self.calendar)
        return .none

      case .view(.didTapAdd):
        return .send(.delegate(.didTapAdd))

      case .view(.didTapPoem(let id)):
        return .send(.delegate(.didSelectPoem(id)))

      case .view(.didTapRevisit):
        guard let poem = state.featuredPoem else { return .none }
        return .send(.delegate(.didSelectPoem(poem.id)))

      case .view(.didTapSettings):
        return .send(.delegate(.didTapSettings))

      case .delegate:
        return .none
      }
    }
  }
}
