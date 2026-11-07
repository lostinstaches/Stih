//
//  AppFlow+Reducer.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import Foundation

@Reducer
struct AppFlow {
  // MARK: - State
  
  @ObservableState
  struct State: Equatable {
    var appDelegate: AppDelegateFeature.State
    var library: LibraryFeature.State
    var path: StackState<Path.State>
    
    init() {
      self.appDelegate = AppDelegateFeature.State()
      self.library = LibraryFeature.State()
      self.path = StackState()
    }
  }
  
  // MARK: - Path
  
  @Reducer
  enum Path {
    case chamber(ChamberFeature)
    case studio(StudioFeature)
  }
  
  // MARK: - Action
  
  enum Action {
    case appDelegate(AppDelegateFeature.Action)
    case library(LibraryFeature.Action)
    case path(StackActionOf<Path>)
  }
  
  // MARK: - Reducer
  
  var body: some ReducerOf<Self> {
    Scope(state: \.appDelegate, action: \.appDelegate) {
      AppDelegateFeature()
    }
    Scope(state: \.library, action: \.library) {
      LibraryFeature()
    }
    Reduce { state, action in
      switch action {
      case .library(.delegate(.handleCreate)):
        state.path.append(.studio(StudioFeature.State()))
        return .none
        
      case .library(.delegate(.handleOpen(let poem))):
        state.path.append(.chamber(ChamberFeature.State(poem: poem)))
        return .none
        
      case .path(.element(id: let id, action: .studio(.delegate(.handleClose)))):
        state.path.pop(from: id)
        return .none
        
      case .path(.element(id: _, action: .studio(.delegate(.handleSavedAndStart(let poem))))):
        state.path.append(.chamber(ChamberFeature.State(poem: poem)))
        return .none
        
      case .path(.element(id: _, action: .chamber(.delegate(.handleClose)))):
        state.path.removeAll()
        return .none
        
      case .appDelegate, .library, .path:
        return .none
      }
    }
    .forEach(\.path, action: \.path)
  }
}

extension AppFlow.Path.State: Equatable {}
