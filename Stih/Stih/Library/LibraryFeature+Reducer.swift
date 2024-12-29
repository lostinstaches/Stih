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
    
    public init() {}
  }
  
  // MARK: - Action
  
  public enum Action: Equatable {
    case destination(PresentationAction<LibraryFeature.Destination.Action>)
    // Placeholder for now
    case didTapCreate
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
