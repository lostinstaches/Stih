//
//  StudioFeature+Reducer.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import Foundation

@Reducer
struct StudioFeature {
  @Dependency(\.date.now) var now
  @Dependency(\.uuid) var uuid
  
  // MARK: - State
  
  @ObservableState
  struct State: Equatable {
    var poemTitle: String
    var poemAuthor: String
    var poemText: String
    var focusedField: Field?
    @Shared(.poems) var poems
    
    init() {
      self.poemTitle = ""
      self.poemAuthor = ""
      self.poemText = ""
    }
  }
  
  // MARK: - Action
  
  enum Action: ViewAction, Equatable {
    case view(View)
    case delegate(Delegate)
    
    enum View: BindableAction, Equatable {
      case binding(BindingAction<State>)
      case didTapBack
      case didTapOutsideInput
      case didTapSaveAndReturn
      case didTapSaveAndStart
    }
    
    enum Delegate: Equatable {
      case handleClose
      case handleSavedAndStart(Poem)
    }
  }
  
  // MARK: - Reducer
  
  var body: some ReducerOf<Self> {
    BindingReducer(action: \.view)
    Reduce { state, action in
      switch action {
      case .view(.didTapBack):
        return .send(.delegate(.handleClose))
        
      case .view(.didTapOutsideInput):
        state.focusedField = nil
        return .none
        
      case .view(.didTapSaveAndReturn):
        guard self.save(&state) != nil else { return .none }
        return .send(.delegate(.handleClose))
        
      case .view(.didTapSaveAndStart):
        guard let poem = self.save(&state) else { return .none }
        return .send(.delegate(.handleSavedAndStart(poem)))
        
      case .view(.binding), .delegate:
        return .none
      }
    }
  }
  
  // MARK: - Saving
  
  private func save(_ state: inout State) -> Poem? {
    guard let poem = Poem(
      id: Poem.ID(rawValue: self.uuid()),
      title: state.poemTitle,
      author: state.poemAuthor,
      text: state.poemText,
      createdAt: self.now
    ) else { return nil }
    state.$poems.withLock { _ = $0.insert(poem, at: 0) }
    return poem
  }
}
