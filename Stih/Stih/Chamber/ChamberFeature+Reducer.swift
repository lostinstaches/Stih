//
//  ChamberFeature+Reducer.swift
//  Stih
//
//  Created by Sereja on 30/12/2024.
//

import ComposableArchitecture
import SwiftUI

// MARK: - ChamberFeature

@Reducer
public struct ChamberFeature {
  public init() {}
  
  // MARK: - State
  
  @ObservableState
  public struct State: Equatable {
    public var title: String
    public var lines: [String]
    public var currentLineIndex: Int = 0
    public var scrollPosition: Int = 0
    public var isPlaying: Bool
    
    public init(poem: Poem) {
      self.isPlaying = false
      self.title = poem.title ?? "Untitled"
      self.lines = poem.poemText.components(separatedBy: "\n").filter { $0 != "" }
    }
  }
  
  // MARK: - Action
  
  public enum Action: Equatable {
    case didTapPlayButton
    case didTapNextButton
    case didTapPreviousButton
    case didTapBack
    case handleTick
  }
  
  private struct TimerID: Hashable {}

  // MARK: - Reducer
  
  public var body: some ReducerOf<Self> {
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
        
      case .didTapNextButton:
        if state.currentLineIndex < state.lines.count - 1 {
          state.currentLineIndex += 1
          state.scrollPosition = max(state.currentLineIndex - 2, 0)
        }
        return .none
        
      case .didTapPreviousButton:
        if state.currentLineIndex > 0 {
          state.currentLineIndex -= 1
          state.scrollPosition = max(state.currentLineIndex - 2, 0)
        }
        return .none
        
      case .handleTick:
        if state.isPlaying, state.currentLineIndex < state.lines.count - 1 {
           state.currentLineIndex += 1
           state.scrollPosition = max(state.currentLineIndex - 2, 0)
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
      currentLineIndex: self.currentLineIndex
    )
  }
}
