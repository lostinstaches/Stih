//
//  LibraryFeature+Reducer.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import Foundation

@Reducer
struct LibraryFeature {
  // MARK: - State
  
  @ObservableState
  struct State: Equatable {
    @SharedReader(.poems) var poems
    
    init() {}
  }
  
  // MARK: - Action
  
  enum Action: ViewAction, Equatable {
    case view(View)
    case delegate(Delegate)
    
    enum View: Equatable {
      case didTapCreate
      case didTapPoem(Poem.ID)
    }
    
    enum Delegate: Equatable {
      case didTapCreate
      case didSelectPoem(Poem)
    }
  }
  
  // MARK: - Reducer
  
  var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      case .view(.didTapCreate):
        return .send(.delegate(.didTapCreate))
        
      case .view(.didTapPoem(let id)):
        guard let poem = state.poems[id: id] else { return .none }
        return .send(.delegate(.didSelectPoem(poem)))
        
      case .delegate:
        return .none
      }
    }
  }
}

extension Poem {
  var formattedAuthor: String {
    guard let author = self.author else { return "Unknown".uppercased() }
    return author.uppercased()
  }
  
  var formattedTitle: String {
    guard let title = self.title else { return "Untitled" }
    return title
  }
  
  var formattedCreationDate: String {
    self.createdAt.formatted(Self.creationDateStyle).uppercased()
  }
  
  private static let creationDateStyle = Date.VerbatimFormatStyle(
    format: "\(day: .twoDigits) \(month: .abbreviated) \(year: .defaultDigits)",
    locale: Locale(identifier: "en_US"),
    timeZone: .current,
    calendar: Calendar(identifier: .gregorian)
  )
}
