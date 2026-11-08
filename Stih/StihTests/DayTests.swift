import Foundation
import Testing

@testable import Stih

@Suite
struct DayTests {
  @Test
  func `half past eleven at night in Los Angeles is still that local day`() throws {
    // given
    let losAngeles = try Self.calendar(timeZone: "America/Los_Angeles")
    let mondayNight = Date(timeIntervalSince1970: 1_794_295_800)

    // when
    let day = Day(mondayNight, calendar: losAngeles)

    // then
    #expect(day == Day(rawValue: 9_443))
    #expect(Day(mondayNight, calendar: Day.utc) == Day(rawValue: 9_444))
  }
}

// MARK: - Helpers

extension DayTests {
  static func calendar(timeZone identifier: String) throws -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try #require(TimeZone(identifier: identifier))
    return calendar
  }
}
