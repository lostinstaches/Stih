//
//  StudioFeature+State.swift
//  Stih
//

import Foundation

extension StudioFeature.State {
  enum Field: Hashable {
    case poemTitle
    case poemAuthor
    case poemText
  }
  
  var canSave: Bool {
    Poem.isValid(text: self.poemText)
  }
}
