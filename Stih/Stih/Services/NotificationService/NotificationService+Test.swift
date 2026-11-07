//
//  NotificationService+Test.swift
//  Stih
//

import Foundation

extension NotificationService {
  static var test: Self {
    Self(
      requestAuthorization: { false },
      scheduleDailyReminder: { _, _ in },
      cancelDailyReminder: {}
    )
  }
}
