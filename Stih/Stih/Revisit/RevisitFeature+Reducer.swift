//
//  RevisitFeature+Reducer.swift
//  Stih
//

import ComposableArchitecture
import Foundation

@Reducer
struct RevisitFeature {
  @Dependency(\.calendar) var calendar
  @Dependency(\.continuousClock) var clock
  @Dependency(\.date.now) var now
  @Dependency(\.withRandomNumberGenerator) var withRandomNumberGenerator

  // MARK: - State

  @ObservableState
  struct State: Equatable {
    @Shared(.poems) var poems
    let poem: Poem
    let number: Int
    var level: HidingLevel
    var hidden: Set<Poem.Word.ID>
    var opened: Set<Poem.Word.ID>
    var cursor: Int
    var playback: Playback
    var isRevealed: Bool
    var stage: Stage

    init(poem: Poem, number: Int) {
      @Dependency(\.withRandomNumberGenerator) var withRandomNumberGenerator
      self.poem = poem
      self.number = number
      self.level = poem.progress.level
      self.hidden = withRandomNumberGenerator { poem.hiddenWords(at: poem.progress.level, using: &$0) }
      self.opened = []
      self.cursor = 0
      self.playback = .paused
      self.isRevealed = false
      self.stage = .reciting
    }
  }

  // MARK: - Action

  enum Action: ViewAction, Equatable {
    case view(View)
    case delegate(Delegate)
    case handleTick
    case handleUndoExpired

    enum View: Equatable {
      case didTapBack
      case didTapFromTop
      case didTapHiddenWord(Poem.Word.ID)
      case didTapPlay
      case didTapRecall(Recall)
      case didTapReveal
      case didTapUndo
      case didSelectLevel(HidingLevel)
    }

    enum Delegate: Equatable {
      case didClose
      case didFinish
    }
  }

  private enum CancelID {
    case timer
    case undo
  }

  // MARK: - Reducer

  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .view(.didTapBack):
        guard case .answered(let answer) = state.stage else { return .send(.delegate(.didClose)) }
        return .merge(.cancel(id: CancelID.undo), self.commit(answer, state: &state))

      case .view(.didTapFromTop):
        state.cursor = 0
        state.isRevealed = false
        return self.pause(&state)

      case .view(.didTapHiddenWord(let id)):
        guard state.hidden.contains(id) else { return .none }
        state.opened.insert(id)
        return .none

      case .view(.didTapPlay):
        switch state.playback {
        case .paused:
          if state.cursor == state.poem.lines.count {
            state.cursor = 0
          }
          state.playback = .playing
          return .run { [clock = self.clock] send in
            for await _ in clock.timer(interval: .seconds(2)) {
              await send(.handleTick)
            }
          }
          .cancellable(id: CancelID.timer, cancelInFlight: true)

        case .playing:
          return self.pause(&state)
        }

      case .view(.didTapRecall(let recall)):
        guard state.stage == .checking else { return .none }
        var poem = state.poem
        let verdict = poem.revisit(
          answer: recall,
          level: state.level,
          hidden: state.hidden,
          opened: state.opened,
          today: Day(self.now, calendar: self.calendar)
        )
        state.stage = .answered(State.Answer(verdict: verdict, poem: poem))
        return .merge(
          self.pause(&state),
          .run { [clock = self.clock] send in
            try await clock.sleep(for: .seconds(4))
            await send(.handleUndoExpired)
          }
          .cancellable(id: CancelID.undo, cancelInFlight: true)
        )

      case .view(.didTapReveal):
        state.isRevealed.toggle()
        state.unlockRecall()
        return .none

      case .view(.didTapUndo):
        guard case .answered = state.stage else { return .none }
        state.stage = .checking
        return .cancel(id: CancelID.undo)

      case .view(.didSelectLevel(let level)):
        guard level != state.level, !state.isAnswered else { return .none }
        let poem = state.poem
        state.level = level
        state.hidden = self.withRandomNumberGenerator { poem.hiddenWords(at: level, using: &$0) }
        state.opened = []
        state.cursor = 0
        state.isRevealed = false
        state.stage = .reciting
        return self.pause(&state)

      case .handleTick:
        state.cursor += 1
        guard state.cursor == state.poem.lines.count else { return .none }
        state.unlockRecall()
        return self.pause(&state)

      case .handleUndoExpired:
        guard case .answered(let answer) = state.stage else { return .none }
        return self.commit(answer, state: &state)

      case .delegate:
        return .none
      }
    }
  }

  // MARK: - Helpers

  private func pause(_ state: inout State) -> Effect<Action> {
    state.playback = .paused
    return .cancel(id: CancelID.timer)
  }

  private func commit(_ answer: State.Answer, state: inout State) -> Effect<Action> {
    state.$poems.withLock { $0[id: answer.poem.id] = answer.poem }
    return .send(.delegate(.didFinish))
  }
}
