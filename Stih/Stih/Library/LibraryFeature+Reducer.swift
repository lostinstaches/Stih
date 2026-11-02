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
    @SharedReader(.poems) var poems
    
    public init() {}
  }
  
  // MARK: - Action
  
  public enum Action: Equatable {
    case didTapCreate
    case didTapOnPoem(Poem.ID)
  }
  
  // MARK: - Reducer Composition
  
  public var body: some ReducerOf<Self> {
    Reduce { state, action in
      switch action {
      // Navigational matters happen in HOR
      case .didTapOnPoem(let poemId):
        return .none
        
      // Navigational matters happen in HOR
      case .didTapCreate:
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
    let formatter = DateFormatter()
    formatter.dateFormat = "dd MMM yyyy"
    formatter.locale = Locale(identifier: "en_US")
    return formatter.string(from: self.creationDate).uppercased()
  }
}
