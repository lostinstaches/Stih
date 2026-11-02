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
    case chamber(ChamberFeature)
  }
  
  @ObservableState
  public struct State: Equatable {
    var appDelegate: AppDelegateFeature.State
    var root: RootFeature.State
    var path: StackState<Path.State>
    @SharedReader(.poems) var poems
    
    public init() {
      self.appDelegate = AppDelegateFeature.State()
      self.root = .library(LibraryFeature.State())
      self.path = .init()
    }
  }
  
  public enum Action {
    case root(RootFeature.Action)
    case path(StackActionOf<Path>)
    case appDelegate(AppDelegateFeature.Action)
  }
  
  public var body: some ReducerOf<Self> {
    CombineReducers {
      Scope(state: \AppFeature.State.appDelegate, action: /AppFeature.Action.appDelegate) {
        AppDelegateFeature()
      }
      Scope(state: \AppFeature.State.root, action: \.root) {
        RootFeature()
      }
      Reduce<Self.State, Self.Action> { state, action in
        switch action {
        case .appDelegate:
          return .none
          
        case .root(.library(.didTapCreate)):
          state.path.append(.studio(StudioFeature.State()))
          return .none
          
        case .root(.library(.didTapOnPoem(let poemId))):
          guard let poem = state.poems.first(where: { $0.id == poemId }) else { return .none }
          state.path.append(.chamber(ChamberFeature.State(poem: poem)))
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
          guard let poem = state.poems.last else { return .none }
          state.path.append(.chamber(ChamberFeature.State(poem: poem)))
          return .none
          
        case .path(.element(id: _, action: .chamber(.didTapBack))):
          state.path.removeAll()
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
