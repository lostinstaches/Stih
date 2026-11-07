//
//  OnboardingFeature+State.swift
//  Stih
//

import Foundation

extension OnboardingFeature.State {
  enum Page: Equatable {
    case why(Headline)
    case how
    case poems
  }

  enum Headline: Equatable {
    case hidden
    case revealed
  }

  var startCount: Int {
    self.picked.count + self.poems.count
  }
}
