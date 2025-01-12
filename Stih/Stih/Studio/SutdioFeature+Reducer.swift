//
//  SutdioFeature+Reducer.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import Foundation

@Reducer
public struct StudioFeature {
  public init() {}
  
  // MARK: - State
  
  @ObservableState
  public struct State: Equatable {
    var poemTitle: String
    var poemText: String
    var focusedField: Field?
    
    enum Field: String, Hashable {
      case poemTitle
      case poemText
    }
    
    public init() {
      self.poemTitle = ""
      self.poemText = ""
    }
  }
  
  // MARK: - Action
  
  public enum Action: BindableAction, Equatable {
    case binding(BindingAction<StudioFeature.State>)
    case didTapBack
    case didTapSaveAndReturn
    case didTapSaveAndStart
  }
  
  // MARK: - Reducer Composition
  
  public var body: some ReducerOf<Self> {
    BindingReducer()
    Reduce { state, action in
      switch action {
      case .didTapBack:
        return .none
        
      case .didTapSaveAndReturn:
        return .none
        
      case .didTapSaveAndStart:
        return .none
        
      case .binding(\.poemTitle):
        return .none
        
      case .binding(\.poemText):
        return .none
        
      case .binding:
        return .none
      }
    }
  }
}

