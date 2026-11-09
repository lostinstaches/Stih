//
//  OnboardingFeature+Reducer.swift
//  Stih
//

import ComposableArchitecture
import Foundation

@Reducer
struct OnboardingFeature {
  @Dependency(\.calendar) var calendar
  @Dependency(\.continuousClock) var clock
  @Dependency(\.date.now) var now

  // MARK: - State

  @ObservableState
  struct State: Equatable {
    @Shared(.poems) var poems
    @Shared(.hasSeenOnboarding) var hasSeenOnboarding
    let starters: [StarterPoem]
    var page: Page
    var picked: Set<UUID>
    @Presents var studio: StudioFeature.State?

    init(starters: [StarterPoem]) {
      self.starters = starters
      self.page = .why(.hidden)
      self.picked = Set(starters.filter(\.isPreselected).map(\.id))
    }
  }

  // MARK: - Action

  enum Action: ViewAction, Equatable {
    case view(View)
    case delegate(Delegate)
    case studio(PresentationAction<StudioFeature.Action>)
    case handleRevealSettled

    enum View: Equatable {
      case didTapBack
      case didTapHiddenWord
      case didTapNext
      case didTapPasteOwn
      case didTapSkip
      case didTapStart
      case didTapStarter(UUID)
    }

    enum Delegate: Equatable {
      case didFinish
    }
  }

  // MARK: - Reducer

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .view(.didTapBack):
        switch state.page {
        case .why: return .none
        case .how: state.page = .why(.revealed)
        case .poems: state.page = .how
        }
        return .none

      case .view(.didTapHiddenWord):
        state.page = .why(.revealed)
        return .none

      case .view(.didTapNext):
        switch state.page {
        case .why(.hidden):
          state.page = .why(.revealed)
          return .run { [clock = self.clock] send in
            try await clock.sleep(for: .seconds(1.1))
            await send(.handleRevealSettled, animation: .default)
          }
          .cancellable(id: CancelID.revealSettle, cancelInFlight: true)
        case .why(.revealed): state.page = .how
        case .how: state.page = .poems
        case .poems: return .none
        }
        return .none

      case .handleRevealSettled:
        guard state.page == .why(.revealed) else { return .none }
        state.page = .how
        return .none

      case .view(.didTapPasteOwn):
        state.studio = StudioFeature.State(canStart: false)
        return .none

      case .view(.didTapSkip):
        state.$hasSeenOnboarding.withLock { $0 = true }
        return .send(.delegate(.didFinish))

      case .view(.didTapStart):
        let today = Day(self.now, calendar: self.calendar)
        let picked = state.starters
          .filter { state.picked.contains($0.id) }
          .compactMap { $0.poem(createdAt: self.now, today: today) }
        state.$poems.withLock { poems in
          for poem in picked where poems[id: poem.id] == nil {
            poems.append(poem)
          }
        }
        state.$hasSeenOnboarding.withLock { $0 = true }
        return .send(.delegate(.didFinish))

      case .view(.didTapStarter(let id)):
        if state.picked.contains(id) {
          state.picked.remove(id)
        } else {
          state.picked.insert(id)
        }
        return .none

      case .studio(.presented(.delegate(.didClose))):
        state.studio = nil
        return .none

      case .studio, .delegate:
        return .none
      }
    }
    .ifLet(\.$studio, action: \.studio) {
      StudioFeature()
    }
  }

  private enum CancelID {
    case revealSettle
  }
}
