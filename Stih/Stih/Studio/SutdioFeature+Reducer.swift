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
    var poemAuthor: String
    var poemText: String
    var focusedField: Field?
    @Shared(.poems) var poems
    
    enum Field: String, Hashable {
      case poemTitle
      case poemAuthor
      case poemText
    }
    
    public init() {
      self.poemTitle = ""
      self.poemAuthor = ""
      self.poemText = ""
    }
  }
  
  // MARK: - Action
  
  public enum Action: BindableAction, Equatable {
    case binding(BindingAction<StudioFeature.State>)
    case didTapBack
    case didTapSaveAndReturn
    case didTapSaveAndStart
    case didTapOutsideInput
  }
  
  // MARK: - Reducer Composition
  
  public var body: some ReducerOf<Self> {
    BindingReducer()
    Reduce { state, action in
      switch action {
      case .didTapBack:
        return .none
        
      case .didTapSaveAndReturn:
        state.$poems.withLock { $0.insert(.init(title: state.poemTitle, author: state.poemAuthor, poemText: state.poemText), at: 0) }
        return .none
        
      case .didTapSaveAndStart:
        state.$poems.withLock { $0.insert(.init(title: state.poemTitle, author: state.poemAuthor, poemText: state.poemText), at: 0) }
        return .none
        
      case .didTapOutsideInput:
        state.focusedField = nil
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

