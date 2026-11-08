//
//  DayChangeService.swift
//  Stih
//

import ComposableArchitecture
import Foundation

@DependencyClient
struct DayChangeService: Sendable {
  var dayChanges: @Sendable () -> AsyncStream<Void> = { .finished }
}

extension DependencyValues {
  var dayChangeService: DayChangeService {
    get { self[DayChangeService.self] }
    set { self[DayChangeService.self] = newValue }
  }
}

extension DayChangeService: DependencyKey {
  static let liveValue = DayChangeService.live
  static let testValue = DayChangeService.test
}
