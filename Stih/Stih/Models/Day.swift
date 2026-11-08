//
//  Day.swift
//  Stih
//

import Foundation

struct Day: Hashable, Comparable, Sendable {
  let rawValue: Int

  init(rawValue: Int) {
    self.rawValue = rawValue
  }

  init(_ date: Date, calendar: Calendar) {
    let components = calendar.dateComponents([.year, .month, .day], from: date)
    guard let midnight = Self.utc.date(from: components) else { preconditionFailure("A calendar day always has a UTC midnight") }
    self.rawValue = Int((midnight.timeIntervalSinceReferenceDate / Self.secondsPerDay).rounded(.down))
  }

  var date: Date {
    Date(timeIntervalSinceReferenceDate: Double(self.rawValue) * Self.secondsPerDay)
  }

  func adding(days: Int) -> Day {
    Day(rawValue: self.rawValue + days)
  }

  static func < (lhs: Day, rhs: Day) -> Bool {
    lhs.rawValue < rhs.rawValue
  }

  static let utc: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    return calendar
  }()

  private static let secondsPerDay: Double = 86_400
}
