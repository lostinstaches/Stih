//
//  ReminderTime.swift
//  Stih
//

import Foundation

enum ReminderTime: Int, CaseIterable, Sendable {
  case morning = 510
  case lunch = 780
  case bedtime = 1320

  var hour: Int {
    self.rawValue / 60
  }

  var minute: Int {
    self.rawValue % 60
  }

  var clock: String {
    String(format: "%d:%02d", self.hour, self.minute)
  }

  var label: String {
    switch self {
    case .morning: "MORNING"
    case .lunch: "LUNCH"
    case .bedtime: "BEDTIME"
    }
  }
}
