//
//  PoemsPerDay.swift
//  Stih
//

import Foundation

struct PoemsPerDay: RawRepresentable, Equatable, Sendable {
  let rawValue: Int

  init?(rawValue: Int) {
    guard Self.range.contains(rawValue) else { return nil }
    self.rawValue = rawValue
  }

  private init(validated rawValue: Int) {
    self.rawValue = rawValue
  }

  var fewer: PoemsPerDay? {
    PoemsPerDay(rawValue: self.rawValue - 1)
  }

  var more: PoemsPerDay? {
    PoemsPerDay(rawValue: self.rawValue + 1)
  }

  static let standard = PoemsPerDay(validated: 3)
  private static let range = 1...5
}
