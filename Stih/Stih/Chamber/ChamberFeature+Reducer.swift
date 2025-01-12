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
    /// The list of lines (poem lines)
    public var lines: [String] = []
    
    /// The index of the current (active) line
    public var currentLineIndex: Int = 0

    public var scrollPosition: Int = 0
    
    /// Flag indicating whether auto-scrolling is playing
    public var isPlaying: Bool = false
    
    public init(
      lines: [String] = [],
      currentLineIndex: Int = 0,
      isPlaying: Bool = false
    ) {
      self.lines = lines
      self.currentLineIndex = currentLineIndex
      self.isPlaying = isPlaying
    }
  }
  
  // MARK: - Action
  
  public enum Action: Equatable {
    /// User tapped the Play/Pause button
    case playPauseButtonTapped
    
    /// User tapped the "next line" button
    case nextButtonTapped
    
    /// User tapped the "previous line" button
    case prevButtonTapped
    
    /// A system tick (fired once per second in isPlaying mode)
    case tick
  }
  
  // MARK: - Environment / TimerID
  
  /// An ID to manage the timer effect in TCA
  private struct TimerID: Hashable {}

  // MARK: - Reducer
  
  public var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .playPauseButtonTapped:
        // Toggle the isPlaying flag
        state.isPlaying.toggle()
        
        if state.isPlaying {
          // If playing is turned on,
          // run a continuous loop that sends .tick once per second
          return .run { send in
            while true {
              try await Task.sleep(for: .seconds(1))
              await send(.tick)
            }
          }
          .cancellable(id: TimerID(), cancelInFlight: true)
        } else {
          // If playing is turned off,
          // cancel the timer
          return .cancel(id: TimerID())
        }
        
      case .nextButtonTapped:
        // Move to the next line if it exists
        if state.currentLineIndex < state.lines.count - 1 {
          state.currentLineIndex += 1
          state.scrollPosition = max(state.currentLineIndex - 2, 0)
        }
        return .none
        
      case .prevButtonTapped:
        // Move to the previous line if it exists
        if state.currentLineIndex > 0 {
          state.currentLineIndex -= 1
          state.scrollPosition = max(state.currentLineIndex - 2, 0)
        }
        return .none
        
      case .tick:
        // Auto-scroll one line down if we haven't reached the end
        if state.isPlaying,
           state.currentLineIndex < state.lines.count - 1 {
           state.currentLineIndex += 1
           state.scrollPosition = max(state.currentLineIndex - 2, 0)
        }
        return .none
      }
    }
  }
}
