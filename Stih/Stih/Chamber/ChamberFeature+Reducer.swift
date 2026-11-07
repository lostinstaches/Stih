//
//  ChamberFeature+Reducer.swift
//  Stih
//
//  Created by Sereja on 30/12/2024.
//

import ComposableArchitecture
import SwiftUI
import Foundation

// MARK: - ChamberFeature

@Reducer
struct ChamberFeature {
  init() {}
  
  // MARK: - State
  
  @ObservableState
  struct State: Equatable {
    var title: String
    var lines: [Poem.Line]
    var currentLineIndex: Int = 0
    var scrollPosition: Int = 0
    var isPlaying: Bool
    var shouldHideSomeWords: Bool
    let hiddenWordIDs: Set<Poem.Word.ID>
    
    init(poem: Poem) {
      @Dependency(\.withRandomNumberGenerator) var withRandomNumberGenerator
      self.isPlaying = false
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
  
  enum Action: Equatable {
    case didTapPlayButton
    case didTapNextButton
    case didTapPreviousButton
    case didTapHideControl
    case didTapRestartButton
    case didTapBack
    case didTapLine(Int)
    case handleTick
  }
  
  private struct TimerID: Hashable {}
  
  // MARK: - Reducer
  
  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .didTapPlayButton:
        state.isPlaying.toggle()
        
        if state.isPlaying {
          return .run { send in
            while true {
              try await Task.sleep(for: .seconds(2))
              await send(.handleTick)
            }
          }
          .cancellable(id: TimerID(), cancelInFlight: true)
        } else {
          return .cancel(id: TimerID())
        }
        
      case .didTapLine(let index):
        state.currentLineIndex = index
        return .none
        
      case .didTapHideControl:
        state.shouldHideSomeWords.toggle()
        return .none
        
      case .didTapRestartButton:
        state.currentLineIndex = 0
        
        return .cancel(id: TimerID())
        
      case .didTapNextButton:
        if state.currentLineIndex < state.lines.count - 1 {
          state.currentLineIndex += 1
          state.scrollPosition = max(state.currentLineIndex - 2, 0)
        }
        return .none
        
      case .didTapPreviousButton:
        state.isPlaying = false
        
        if state.currentLineIndex > 0 {
          state.currentLineIndex -= 1
          state.scrollPosition = max(state.currentLineIndex - 2, 0)
        }
        return .none
        
      case .handleTick:
        if state.isPlaying, state.currentLineIndex < state.lines.count - 1 {
          state.currentLineIndex += 1
          state.scrollPosition = max(state.currentLineIndex - 2, 0)
        } else if state.currentLineIndex == state.lines.count - 1 {
          state.isPlaying = false
        }
        return .none
        
      case .didTapBack:
        return .none
      }
    }
  }
}

extension ChamberFeature.State {
  var poemFlowVM: PoemFlowVM {
    .init(
      lines: self.lines,
      currentLineIndex: self.currentLineIndex,
      shouldHideSomeWords: self.shouldHideSomeWords,
      hiddenWordIDs: self.hiddenWordIDs
    )
  }
}
