//
//  DayChangeService+Test.swift
//  Stih
//

import Foundation

extension DayChangeService {
  static var test: Self {
    Self(
      dayChanges: { .finished }
    )
  }
}
