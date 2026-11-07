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
  // MARK: - State

  @ObservableState
  struct State: Equatable {
    var today: TodayFeature.State
    var path: StackState<Path.State>
    @Presents var destination: Destination.State?

    init() {
      self.today = TodayFeature.State()
      self.path = StackState()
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
    case settings(SettingsFeature)
    case studio(StudioFeature)
  }

  // MARK: - Action

  enum Action {
    case today(TodayFeature.Action)
    case path(StackActionOf<Path>)
    case destination(PresentationAction<Destination.Action>)
  }

  // MARK: - Reducer

  var body: some ReducerOf<Self> {
    Scope(state: \.today, action: \.today) {
      TodayFeature()
    }
    Reduce { state, action in
      switch action {
      case .today(.delegate(.didTapAdd)):
        state.destination = .studio(StudioFeature.State())
        return .none

      case .today(.delegate(.didSelectPoem(let id))):
        guard let poem = state.today.poems[id: id], let index = state.today.poems.index(id: id) else { return .none }
        state.path.append(.revisit(RevisitFeature.State(poem: poem, number: index + 1)))
        return .none

      case .today(.delegate(.didTapSettings)):
        state.destination = .settings(SettingsFeature.State())
        return .none

      case .destination(.presented(.studio(.delegate(.didClose)))),
        .destination(.presented(.settings(.delegate(.didClose)))):
        state.destination = nil
        return .none

      case .destination(.presented(.studio(.delegate(.didSaveAndStart(let poem))))):
        state.destination = nil
        state.path.append(.revisit(RevisitFeature.State(poem: poem, number: state.today.poems.count)))
        return .none

      case .path(.element(id: _, action: .revisit(.delegate(.didClose)))),
        .path(.element(id: _, action: .revisit(.delegate(.didFinish)))):
        state.path.removeAll()
        return .none

      case .today, .path, .destination:
        return .none
      }
    }
    .forEach(\.path, action: \.path)
    .ifLet(\.$destination, action: \.destination)
  }
}

extension AppFlow.Path.State: Equatable {}
extension AppFlow.Destination.State: Equatable {}
