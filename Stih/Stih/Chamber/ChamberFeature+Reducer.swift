//
//  ChamberFeature+Reducer.swift
//  Stih
//
//  Created by Sereja on 30/12/2024.
//

import ComposableArchitecture
import SwiftUI
import Foundation

@Reducer
struct ChamberFeature {
  // MARK: - State
  
  @ObservableState
  struct State: Equatable {
    var title: String
    var lines: [Poem.Line]
    var cursor: LineCursor
    var playback: Playback
    var shouldHideSomeWords: Bool
    let hiddenWordIDs: Set<Poem.Word.ID>
    
    init(poem: Poem) {
      @Dependency(\.withRandomNumberGenerator) var withRandomNumberGenerator
      self.cursor = LineCursor(lineCount: poem.lines.count)
      self.playback = .paused
      self.title = poem.title ?? "Untitled"
      self.lines = poem.lines
      self.shouldHideSomeWords = false
      self.hiddenWordIDs = withRandomNumberGenerator { generator in
        Set(
          poem.lines
            .flatMap(\.words)
            .filter { $0.id.index != 0 && $0.text.count > 3 && Bool.random(using: &generator) }
            .map(\.id)
        )
      }
    }
  }
  
  // MARK: - Action
  
  enum Action: ViewAction, Equatable {
    case view(View)
    case delegate(Delegate)
    case handleTick
    
    enum View: Equatable {
      case didTapBack
      case didTapHide
      case didTapLine(Int)
      case didTapNext
      case didTapPlay
      case didTapPrevious
      case didTapRestart
    }
    
    enum Delegate: Equatable {
      case handleClose
    }
  }
  
  private enum CancelID {
    case timer
  }
  
  @Dependency(\.continuousClock) var clock
  
  // MARK: - Reducer
  
  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .view(.didTapPlay):
        switch state.playback {
        case .paused:
          if state.cursor.isAtEnd {
            state.cursor.move(to: 0)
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
        
      case .view(.didTapLine(let index)):
        state.cursor.move(to: index)
        return .none
        
      case .view(.didTapHide):
        state.shouldHideSomeWords.toggle()
        return .none
        
      case .view(.didTapRestart):
        state.cursor.move(to: 0)
        return self.pause(&state)
        
      case .view(.didTapNext):
        state.cursor.move(to: state.cursor.index + 1)
        return .none
        
      case .view(.didTapPrevious):
        state.cursor.move(to: state.cursor.index - 1)
        return self.pause(&state)
        
      case .handleTick:
        guard !state.cursor.isAtEnd else { return self.pause(&state) }
        state.cursor.move(to: state.cursor.index + 1)
        return .none
        
      case .view(.didTapBack):
        return .send(.delegate(.handleClose))
        
      case .delegate:
        return .none
      }
    }
  }
  
  // MARK: - Playback
  
  private func pause(_ state: inout State) -> Effect<Action> {
    state.playback = .paused
    return .cancel(id: CancelID.timer)
  }
}

extension ChamberFeature.State {
  var poemFlowVM: PoemFlowVM {
    .init(
      lines: self.lines,
      currentLineIndex: self.cursor.index,
      shouldHideSomeWords: self.shouldHideSomeWords,
      hiddenWordIDs: self.hiddenWordIDs
    )
  }
}
