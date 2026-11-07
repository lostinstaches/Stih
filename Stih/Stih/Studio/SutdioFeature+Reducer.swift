//
//  SutdioFeature+Reducer.swift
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
  
  init() {}
  
  // MARK: - State
  
  @ObservableState
  struct State: Equatable {
    var poemTitle: String
    var poemAuthor: String
    var poemText: String
    var focusedField: Field?
    @Shared(.poems) var poems
    
    var canSave: Bool {
      Poem.isValid(text: self.poemText)
    }
    
    enum Field: String, Hashable {
      case poemTitle
      case poemAuthor
      case poemText
    }
    
    init() {
      self.poemTitle = ""
      self.poemAuthor = ""
      self.poemText = ""
    }
  }
  
  // MARK: - Action
  
  enum Action: BindableAction, Equatable {
    case binding(BindingAction<StudioFeature.State>)
    case didTapBack
    case didTapSaveAndReturn
    case didTapSaveAndStart
    case didTapOutsideInput
    case delegate(Delegate)
    
    enum Delegate: Equatable {
      case handleSavedAndStart(Poem)
    }
  }
  
  // MARK: - Reducer Composition
  
  var body: some ReducerOf<Self> {
    BindingReducer()
    Reduce { state, action in
      switch action {
      case .didTapBack:
        return .none
        
      case .didTapSaveAndReturn:
        self.save(&state)
        return .none
        
      case .didTapSaveAndStart:
        guard let poem = self.save(&state) else { return .none }
        return .send(.delegate(.handleSavedAndStart(poem)))
        
      case .delegate:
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
  
  @discardableResult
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

