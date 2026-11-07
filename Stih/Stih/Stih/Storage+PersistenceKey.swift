//
//  Storage+PersistenceKey.swift
//  Stih
//
//  Created by Igor Katselenbogen on 12/01/25.
//

import ComposableArchitecture
import Foundation

extension SharedKey where Self == FileStorageKey<IdentifiedArrayOf<Poem>>.Default {
  static var poems: Self {
    let url = URL.documentsDirectory.appending(path: "poems.json")
    return Self[
      .fileStorage(
        url,
        decode: { data in
          @Dependency(\.date.now) var now
          @Dependency(\.calendar) var calendar
          return try PoemLibraryFile.poems(from: data, storedAt: url, today: Day(now, calendar: calendar), now: now)
        },
        encode: { try PoemLibraryFile.data(from: $0) }
      ),
      default: []
    ]
  }
}

extension SharedKey where Self == AppStorageKey<PoemsPerDay>.Default {
  static var poemsPerDay: Self {
    Self[.appStorage("poemsPerDay"), default: .standard]
  }
}

extension SharedKey where Self == AppStorageKey<ReminderTime?> {
  static var reminder: Self {
    .appStorage("reminder")
  }
}

extension SharedKey where Self == AppStorageKey<Bool>.Default {
  static var hasSeenReminderPrompt: Self {
    Self[.appStorage("hasSeenReminderPrompt"), default: false]
  }
}

extension SharedKey where Self == AppStorageKey<Bool>.Default {
  static var hasSeenOnboarding: Self {
    Self[.appStorage("hasSeenOnboarding"), default: false]
  }
}
