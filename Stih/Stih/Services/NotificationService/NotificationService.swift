//
//  NotificationService.swift
//  Stih
//

import ComposableArchitecture
import Foundation

@DependencyClient
struct NotificationService: Sendable {
  var requestAuthorization: @Sendable () async -> Bool = { false }
  var scheduleReminder: @Sendable (_ notification: ReminderNotification) async -> Void
  var cancelReminder: @Sendable () async -> Void
  var openSettings: @Sendable () async -> Void
}

extension DependencyValues {
  var notificationService: NotificationService {
    get { self[NotificationService.self] }
    set { self[NotificationService.self] = newValue }
  }
}

extension NotificationService: DependencyKey {
  static let liveValue = NotificationService.live
  static let testValue = NotificationService.test
}
