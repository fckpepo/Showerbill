import XCTest
@testable import ShowerbillKit

final class BillingCycleTests: XCTestCase {
    private var calendar: Calendar!

    override func setUp() {
        super.setUp()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        self.calendar = calendar
    }

    func testCycleStartsOnResetDay() {
        let cycle = BillingCycle.containing(date(2026, 3, 10), resetDay: 10, calendar: calendar)
        XCTAssertEqual(cycle.start, date(2026, 3, 10, hour: 0))
        XCTAssertEqual(cycle.end, date(2026, 4, 10, hour: 0))
        XCTAssertTrue(cycle.contains(date(2026, 3, 10, hour: 0)))
        XCTAssertFalse(cycle.contains(date(2026, 4, 10, hour: 0)))
    }

    func testDateBeforeResetDayUsesPreviousMonth() {
        let cycle = BillingCycle.containing(date(2026, 3, 9), resetDay: 10, calendar: calendar)
        XCTAssertEqual(cycle.start, date(2026, 2, 10, hour: 0))
        XCTAssertEqual(cycle.end, date(2026, 3, 10, hour: 0))
    }

    func testYearBoundary() {
        let cycle = BillingCycle.containing(date(2026, 1, 3), resetDay: 5, calendar: calendar)
        XCTAssertEqual(cycle.start, date(2025, 12, 5, hour: 0))
        XCTAssertEqual(cycle.end, date(2026, 1, 5, hour: 0))
    }

    func testResetDayClampsInShortMonths() {
        let midMarch = BillingCycle.containing(date(2026, 3, 15), resetDay: 31, calendar: calendar)
        XCTAssertEqual(midMarch.start, date(2026, 2, 28, hour: 0))
        XCTAssertEqual(midMarch.end, date(2026, 3, 31, hour: 0))

        let endOfMarch = BillingCycle.containing(date(2026, 3, 31), resetDay: 31, calendar: calendar)
        XCTAssertEqual(endOfMarch.start, date(2026, 3, 31, hour: 0))
        XCTAssertEqual(endOfMarch.end, date(2026, 4, 30, hour: 0))
    }

    func testLeapYearFebruaryClamp() {
        let cycle = BillingCycle.containing(date(2024, 3, 1), resetDay: 31, calendar: calendar)
        XCTAssertEqual(cycle.start, date(2024, 2, 29, hour: 0))
        XCTAssertEqual(cycle.end, date(2024, 3, 31, hour: 0))
    }

    func testRecentCyclesAreContiguous() {
        let cycles = BillingCycle.recent(3, containing: date(2026, 5, 20), resetDay: 10, calendar: calendar)
        XCTAssertEqual(cycles.count, 3)
        XCTAssertEqual(cycles[0].end, cycles[1].start)
        XCTAssertEqual(cycles[1].end, cycles[2].start)
        XCTAssertTrue(cycles[2].contains(date(2026, 5, 20)))
        XCTAssertEqual(cycles[2].start, date(2026, 5, 10, hour: 0))
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        var parts = DateComponents()
        parts.calendar = calendar
        parts.timeZone = calendar.timeZone
        parts.year = year
        parts.month = month
        parts.day = day
        parts.hour = hour
        parts.minute = 0
        parts.second = 0
        return calendar.date(from: parts)!
    }
}
