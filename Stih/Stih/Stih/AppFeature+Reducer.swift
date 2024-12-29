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
  @ObservableState
  public struct State: Equatable {
    var root: RootFeature.State
    
    public init() {
      self.root = .library(LibraryFeature.State())
    }
  }
  
  public enum Action: Equatable {
    case root(RootFeature.Action)
  }
  
  public var body: some ReducerOf<Self> {
    CombineReducers {
      Scope(state: \AppFeature.State.root, action: \.root) {
        RootFeature()
      }
      Reduce<Self.State, Self.Action> { state, action in
        switch action {
        case .root:
          return .none
        }
      }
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
