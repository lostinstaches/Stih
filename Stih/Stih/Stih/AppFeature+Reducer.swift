//
//  AppFeature+Reducer.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import Foundation

@Reducer
public struct AppFeature {
  @Reducer(state: .equatable)
  public enum Path {
    case studio(StudioFeature)
  }
  
  @ObservableState
  public struct State: Equatable {
    var root: RootFeature.State
    var path: StackState<Path.State>
    
    public init() {
      self.root = .library(LibraryFeature.State())
      self.path = .init()
    }
  }
  
  public enum Action {
    case root(RootFeature.Action)
    case path(StackActionOf<Path>)
  }
  
  public var body: some ReducerOf<Self> {
    CombineReducers {
      Scope(state: \AppFeature.State.root, action: \.root) {
        RootFeature()
      }
      Reduce<Self.State, Self.Action> { state, action in
        switch action {
        case .root(.library(.didTapCreate)):
          state.path.append(.studio(StudioFeature.State()))
          return .none
          
        case .root(.library(.didTapOnPoem(let poemId))):
          // state.path.append(#CHAMBER)
          return .none
          
        case .root(.library):
          return .none
          
        case .path(.element(id: let elementId, action: .studio(.didTapBack))):
          state.path.pop(from: elementId)
          return .none
          
          
        case .path(.element(id: let elementId, action: .studio(.didTapSaveAndReturn))):
          state.path.pop(from: elementId)
          return .none
          
        case .path(.element(id: _, action: .studio(.didTapSaveAndStart))):
          // state.path.append(#CHAMBER)
          return .none
          
        case .path:
          return .none
        }
      }
      .forEach(\.path, action: \.path)
    }
  }
}

// MARK: - Root Feature

extension AppFeature {
  @Reducer
  public struct RootFeature {
    @ObservableState
    public enum State: Equatable {
      case library(LibraryFeature.State)
    }

    public enum Action: Equatable {
      case library(LibraryFeature.Action)
    }

    public var body: some ReducerOf<Self> {
      Scope(state: \.library, action: \.library) {
        LibraryFeature()
      }
    }
  }
}
