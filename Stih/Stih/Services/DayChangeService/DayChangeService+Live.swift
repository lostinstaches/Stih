//
//  DayChangeService+Live.swift
//  Stih
//

import ComposableArchitecture
import Foundation
import UIKit

extension DayChangeService {
  static var live: Self {
    Self(
      dayChanges: {
        AsyncStream { continuation in
          let observer = NotificationCenter.default.addObserver(
            forName: UIApplication.significantTimeChangeNotification,
            object: nil,
            queue: nil
          ) { _ in
            continuation.yield()
          }
          let token = UncheckedSendable(observer)
          continuation.onTermination = { _ in
            NotificationCenter.default.removeObserver(token.value)
          }
        }
      }
    )
  }
}
