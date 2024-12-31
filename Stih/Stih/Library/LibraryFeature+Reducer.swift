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
    @Presents var destination: LibraryFeature.Destination.State?
    var poems: [Poem]
    
    public init() {
      self.poems = .mock
    }
  }
  
  // MARK: - Action
  
  public enum Action: Equatable {
    case destination(PresentationAction<LibraryFeature.Destination.Action>)
    case didTapCreate
    case didTapOnPoem(Poem.ID)
  }
  
  // MARK: - Destinations

  @Reducer(state: .equatable, action: .equatable)
  public enum Destination {
    case studio(StudioFeature)
  }
  
  // MARK: - Reducer Composition
  
  public var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .didTapOnPoem(let poemId):
        #warning("TODO: Connect to Serejas part")
        return .none
        
      case .didTapCreate:
        state.destination = .studio(StudioFeature.State())
        return .none
        
      case .destination(.presented):
        return .none
        
      case .destination(.dismiss):
        return .none
      }
    }
    .ifLet(\.$destination, action: \.destination) {
      Destination.body
    }
  }
}
