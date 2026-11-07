//
//  NotificationService+Live.swift
//  Stih
//

import Foundation
import UserNotifications

extension NotificationService {
  static var live: Self {
    Self(
      requestAuthorization: {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
      },
      scheduleDailyReminder: { time, body in
        let content = UNMutableNotificationContent()
        content.body = body
        content.sound = .default
        var components = DateComponents()
        components.hour = time.hour
        components.minute = time.minute
        let request = UNNotificationRequest(
          identifier: Self.dailyReminderID,
          content: content,
          trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        )
        try? await UNUserNotificationCenter.current().add(request)
      },
      cancelDailyReminder: {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.dailyReminderID])
      }
    )
  }

  private static let dailyReminderID = "daily-reminder"
}
