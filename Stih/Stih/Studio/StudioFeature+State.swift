//
//  StudioFeature+State.swift
//  Stih
//

import Foundation

extension StudioFeature.State {
  var canSave: Bool {
    Poem.isValid(text: self.poemText)
  }

  var hasDraft: Bool {
    !(self.poemTitle + self.poemAuthor + self.poemText).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }
}
