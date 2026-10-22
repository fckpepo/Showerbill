import XCTest
@testable import BanhoKit

final class StatsAchievementTests: XCTestCase {
    private var calendar: Calendar!

    override func setUp() {
        super.setUp()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        self.calendar = calendar
    }

    func testAveragesIgnoreOpenShowerButTotalsIncludeIt() {
        let cycle = BillingCycle(start: date(2026, 3, 1, hour: 0), end: date(2026, 4, 1, hour: 0))
        let completed = shower(day: 2, minutes: 10, complete: true)
        let open = shower(day: 3, minutes: 4, complete: false)
        let stats = StatsEngine.stats(showers: [completed, open], cycle: cycle)
        XCTAssertEqual(stats.showerCount, 2)
        XCTAssertEqual(stats.completedCount, 1)
        XCTAssertEqual(stats.averageDuration, 600, accuracy: 0.001)
        XCTAssertEqual(stats.totalDuration, 840, accuracy: 0.001)
        XCTAssertEqual(stats.longest?.id, completed.id)
    }

    func testEmptyCycle() {
        let cycle = BillingCycle(start: date(2026, 3, 1, hour: 0), end: date(2026, 4, 1, hour: 0))
        let stats = StatsEngine.stats(showers: [], cycle: cycle)
        XCTAssertEqual(stats.showerCount, 0)
        XCTAssertEqual(stats.averageDuration, 0)
        XCTAssertEqual(stats.averageCost, 0)
        XCTAssertNil(stats.longest)
        XCTAssertNil(stats.shortest)
    }

    func testShowerOutsideCycleIsIgnored() {
        let cycle = BillingCycle(start: date(2026, 3, 10, hour: 0), end: date(2026, 4, 10, hour: 0))
        let before = shower(on: date(2026, 3, 9, hour: 8), minutes: 10, complete: true)
        let inside = shower(on: date(2026, 3, 10, hour: 0), minutes: 8, complete: true)
        let atEnd = shower(on: date(2026, 4, 10, hour: 0), minutes: 8, complete: true)
        let stats = StatsEngine.stats(showers: [before, inside, atEnd], cycle: cycle)
        XCTAssertEqual(stats.completed.map(\.id), [inside.id])
    }

    func testTenPercentFasterAndLongestShortest() {
        let base = date(2026, 3, 2, hour: 7)
        let slowA = shower(on: base, minutes: 700.0 / 60.0, complete: true)
        let slowB = shower(on: base.addingTimeInterval(3600), minutes: 700.0 / 60.0, complete: true)
        let fast = shower(on: base.addingTimeInterval(7200), minutes: 600.0 / 60.0, complete: true)
        let group = [slowA, slowB, fast]
        let fastInsights = AchievementEngine.insights(for: fast, in: group)
        XCTAssertTrue(fastInsights.contains(.faster(percent: 10)))
        XCTAssertTrue(fastInsights.contains(.shortest))

        let slowInsights = AchievementEngine.insights(for: slowA, in: group)
        XCTAssertTrue(slowInsights.contains(.longest))
        XCTAssertFalse(slowInsights.contains(.faster(percent: 10)))
    }

    func testEqualShowersHaveNoRanking() {
        let a = shower(day: 2, minutes: 10, complete: true)
        let b = shower(day: 3, minutes: 10, complete: true)
        XCTAssertEqual(AchievementEngine.insights(for: a, in: [a, b]), [])
    }

    func testSlowerAndLongerInsights() {
        let short = shower(day: 2, minutes: 100.0 / 60.0, complete: true)
        let mid = shower(day: 3, minutes: 200.0 / 60.0, complete: true)
        let long = shower(day: 4, minutes: 300.0 / 60.0, complete: true)
        let group = [short, mid, long]
        XCTAssertTrue(AchievementEngine.insights(for: short, in: group).contains(.faster(percent: 50)))
        XCTAssertTrue(AchievementEngine.insights(for: short, in: group).contains(.shortest))
        XCTAssertTrue(AchievementEngine.insights(for: long, in: group).contains(.slower(percent: 50)))
        XCTAssertTrue(AchievementEngine.insights(for: long, in: group).contains(.longest))
    }

    func testStreakAcrossMonthBoundary() {
        let days = [
            date(2026, 1, 30, hour: 8),
            date(2026, 1, 31, hour: 8),
            date(2026, 2, 1, hour: 8)
        ].map { shower(on: $0, minutes: 6, complete: true) }
        XCTAssertEqual(AchievementEngine.bestStreak(showers: days, calendar: calendar), 3)
        XCTAssertEqual(
            AchievementEngine.currentStreak(showers: days, now: date(2026, 2, 1, hour: 20), calendar: calendar),
            3
        )
        XCTAssertEqual(
            AchievementEngine.currentStreak(showers: days, now: date(2026, 2, 2, hour: 12), calendar: calendar),
            3
        )
        XCTAssertEqual(
            AchievementEngine.currentStreak(showers: days, now: date(2026, 2, 3, hour: 12), calendar: calendar),
            0
        )
    }

    func testBrokenDaysDoNotCountAsStreak() {
        let showers = [
            shower(on: date(2026, 1, 1, hour: 8), minutes: 5, complete: true),
            shower(on: date(2026, 1, 3, hour: 8), minutes: 5, complete: true)
        ]
        XCTAssertEqual(AchievementEngine.bestStreak(showers: showers, calendar: calendar), 1)
    }

    func testAchievementMilestones() {
        let now = date(2026, 3, 10, hour: 12)
        XCTAssertFalse(unlocked(.first, showers: [], now: now))

        let one = [shower(day: 10, minutes: 8, complete: true)]
        XCTAssertTrue(unlocked(.first, showers: one, now: now))
        XCTAssertFalse(unlocked(.quick, showers: one, now: now))
        XCTAssertFalse(unlocked(.longShower, showers: one, now: now))

        let quick = [shower(day: 10, minutes: 4, complete: true)]
        XCTAssertTrue(unlocked(.quick, showers: quick, now: now))

        let long = [shower(day: 10, minutes: 21, complete: true)]
        XCTAssertTrue(unlocked(.longShower, showers: long, now: now))

        let many = (1...10).map { shower(day: $0, minutes: 8, complete: true) }
        XCTAssertTrue(unlocked(.ten, showers: many, now: date(2026, 3, 12, hour: 12)))
        XCTAssertTrue(unlocked(.streak3, showers: many, now: date(2026, 3, 12, hour: 12)))
        XCTAssertFalse(unlocked(.twentyFive, showers: many, now: date(2026, 3, 12, hour: 12)))
    }

    func testUnderAverageAchievement() {
        let now = date(2026, 3, 6, hour: 12)
        let showers = [
            shower(day: 2, minutes: 700.0 / 60.0, complete: true),
            shower(day: 3, minutes: 700.0 / 60.0, complete: true),
            shower(day: 4, minutes: 600.0 / 60.0, complete: true)
        ]
        XCTAssertTrue(unlocked(.underAverage, showers: showers, now: now))
    }

    func testDailyBucketsSumAndFillGaps() {
        let cycle = BillingCycle(start: date(2026, 3, 1, hour: 0), end: date(2026, 3, 5, hour: 0))
        let first = shower(on: date(2026, 3, 1, hour: 8), minutes: 10, complete: true, cost: 1)
        let second = shower(on: date(2026, 3, 1, hour: 21), minutes: 5, complete: true, cost: 2)
        let later = shower(on: date(2026, 3, 3, hour: 8), minutes: 8, complete: true, cost: 4)
        let buckets = StatsEngine.dailyBuckets(
            showers: [first, second, later],
            cycle: cycle,
            now: date(2026, 3, 4, hour: 12),
            calendar: calendar
        )
        XCTAssertEqual(buckets.count, 4)
        XCTAssertEqual(buckets[0].duration, 15 * 60, accuracy: 0.001)
        XCTAssertEqual(buckets[0].cost, 3, accuracy: 0.001)
        XCTAssertEqual(buckets[1].duration, 0)
        XCTAssertEqual(buckets[2].cost, 4, accuracy: 0.001)
    }

    func testPortugueseStrings() {
        XCTAssertEqual(L10n.startShower, "Iniciar banho")
        XCTAssertEqual(L10n.stopShower, "Encerrar banho")
        XCTAssertEqual(L10n.estimate, "Estimativa aproximada")
        XCTAssertEqual(L10n.unlockOnIPhone, "Desbloqueie no iPhone")
        XCTAssertEqual(L10n.restore, "Restaurar compras")
        XCTAssertEqual(L10n.faster(percent: 10), "10% mais rápido que a média do mês")
        XCTAssertEqual(L10n.longest, "Banho mais longo do período")
        XCTAssertEqual(L10n.showerCount(3), "3 banhos")
    }

    private func unlocked(_ id: String, showers: [ShowerSummary], now: Date) -> Bool {
        AchievementEngine.evaluate(showers: showers, resetDay: 1, now: now, calendar: calendar)
            .first { $0.id == id }?
            .isUnlocked ?? false
    }

    private func shower(day: Int, minutes: Double, complete: Bool, cost: Double = 1) -> ShowerSummary {
        shower(on: date(2026, 3, day, hour: 7), minutes: minutes, complete: complete, cost: cost)
    }

    private func shower(on start: Date, minutes: Double, complete: Bool, cost: Double = 1) -> ShowerSummary {
        let duration = minutes * 60
        return ShowerSummary(
            id: UUID(),
            startedAt: start,
            endedAt: complete ? start.addingTimeInterval(duration) : nil,
            duration: duration,
            energyCost: cost,
            waterCost: 0,
            preset: .morno,
            heat: .electric,
            isComplete: complete
        )
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int) -> Date {
        var parts = DateComponents()
        parts.calendar = calendar
        parts.timeZone = calendar.timeZone
        parts.year = year
        parts.month = month
        parts.day = day
        parts.hour = hour
        return calendar.date(from: parts)!
    }
}

private extension String {
    static let first = AchievementID.first
    static let ten = AchievementID.ten
    static let twentyFive = AchievementID.twentyFive
    static let streak3 = AchievementID.streak3
    static let quick = AchievementID.quick
    static let underAverage = AchievementID.underAverage
    static let longShower = AchievementID.longShower
}
