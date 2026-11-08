//
//  NotificationService+Live.swift
//  Stih
//

import Foundation
import UIKit
import UserNotifications

extension NotificationService {
  static var live: Self {
    Self(
      requestAuthorization: {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
      },
      scheduleReminder: { notification in
        let content = UNMutableNotificationContent()
        content.body = notification.body
        content.sound = .default
        let request = UNNotificationRequest(
          identifier: Self.reminderID,
          content: content,
          trigger: UNCalendarNotificationTrigger(dateMatching: notification.date, repeats: false)
        )
        try? await UNUserNotificationCenter.current().add(request)
      },
      cancelReminder: {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.reminderID])
      },
      openSettings: {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        await MainActor.run {
          UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
      }
    )
  }

  private static let reminderID = "daily-reminder"
}
