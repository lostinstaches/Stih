//
//  Reminder.swift
//  Stih
//

import Foundation

struct ReminderNotification: Equatable, Sendable {
  let date: DateComponents
  let body: String
}

extension Collection where Element == Poem {
  func reminderNotification(at time: ReminderTime, now: Date, calendar: Calendar, perDay: PoemsPerDay) -> ReminderNotification? {
    let today = Day(now, calendar: calendar)
    let isLaterToday = calendar.date(from: time.dateComponents(on: today)).map { $0 > now } ?? false
    let day = isLaterToday && !self.dailyQueue(today: today, perDay: perDay).isEmpty ? today : self.nextRevisit(after: today)
    guard let day, let poem = self.dailyQueue(today: day, perDay: perDay).first else { return nil }
    return ReminderNotification(date: time.dateComponents(on: day), body: poem.firstLine)
  }
}

extension ReminderTime {
  func dateComponents(on day: Day) -> DateComponents {
    var components = Day.utc.dateComponents([.year, .month, .day], from: day.date)
    components.hour = self.hour
    components.minute = self.minute
    return components
  }
}
