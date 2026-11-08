//
//  NotificationService+Test.swift
//  Stih
//

import Foundation

extension NotificationService {
  static var test: Self {
    Self(
      requestAuthorization: { false },
      scheduleReminder: { _ in },
      cancelReminder: {},
      openSettings: {}
    )
  }
}
