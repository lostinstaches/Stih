//
//  LibraryFeature+Reducer.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import Foundation

@Reducer
public struct LibraryFeature {
  public init() {}
  
  // MARK: - State
  
  @ObservableState
  public struct State: Equatable {
    var poems: [Poem]
    
    public init() {
      self.poems = .mock
    }
  }
  
  // MARK: - Action
  
  public enum Action: Equatable {
    case didTapCreate
    case didTapOnPoem(Poem.ID)
  }
  
  // MARK: - Reducer Composition
  
  public var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      // Navigational matters happen in HOR
      case .didTapOnPoem(let poemId):
        return .none
        
      // Navigational matters happen in HOR
      case .didTapCreate:
        return .none
      }
    }
  }
}
