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
    public var shouldHideSomeWords: Bool
    public var potentialIndexesToHide: Set<Int> = []
    
    public init(poem: Poem) {
      self.isPlaying = false
      self.title = poem.title ?? "Untitled"
      self.lines = poem.poemText.components(separatedBy: "\n").filter { $0 != "" }
      self.shouldHideSomeWords = false
      self.potentialIndexesToHide = self.computePotentialIndexesToHide(for: self.lines)
    }
  }
  
  // MARK: - Action
  
  public enum Action: Equatable {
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
      potentialIndexesToHide: self.potentialIndexesToHide
    )
  }
  
  private func computePotentialIndexesToHide(for lines: [String]) -> Set<Int> {
    var answer: Set<Int> = []
    var currentWord = 0
    
    for line in lines {
      let words = line.components(separatedBy: " ")
      for (index, word) in words.enumerated() {
        // Skip the first word and very short words
        if index != 0 && word.count > 3 && Bool.random() {
          answer.insert(currentWord)
        }
        currentWord += 1
      }
    }
    return answer
  }
}
