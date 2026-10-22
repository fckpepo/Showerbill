import XCTest
@testable import ShowerbillKit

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

    func testLocalizedCatalog() {
        let pt = Locale(identifier: "pt-BR")
        XCTAssertEqual(L10n.text("timer.start", fallback: "x", locale: pt), "Iniciar banho")
        XCTAssertEqual(L10n.text("timer.stop", fallback: "x", locale: pt), "Encerrar banho")
        XCTAssertEqual(L10n.text("timer.estimate", fallback: "x", locale: pt), "Estimativa aproximada")
        XCTAssertEqual(L10n.text("pay.watch.title", fallback: "x", locale: pt), "Desbloqueie no iPhone")
        XCTAssertEqual(L10n.text("pay.restore", fallback: "x", locale: pt), "Restaurar compras")
        XCTAssertEqual(L10n.faster(percent: 10, locale: pt), "10% mais rápido que a média do mês")
        XCTAssertEqual(L10n.text("rank.longest", fallback: "x", locale: pt), "Banho mais longo do período")
        XCTAssertEqual(L10n.showerCount(1, locale: pt), "1 banho")
        XCTAssertEqual(L10n.showerCount(3, locale: pt), "3 banhos")
        XCTAssertEqual(L10n.dayCount(1, locale: pt), "1 dia")
        XCTAssertEqual(L10n.dayCount(3, locale: pt), "3 dias")

        let en = Locale(identifier: "en")
        XCTAssertEqual(L10n.text("timer.start", fallback: "x", locale: en), "Start shower")
        XCTAssertEqual(L10n.text("pay.watch.title", fallback: "x", locale: en), "Unlock on iPhone")
        XCTAssertEqual(L10n.faster(percent: 10, locale: en), "10% faster than this month's average")
        XCTAssertEqual(L10n.slower(percent: 10, locale: en), "10% longer than this month's average")
        XCTAssertEqual(L10n.showerCount(1, locale: en), "1 shower")
        XCTAssertEqual(L10n.showerCount(3, locale: en), "3 showers")
        XCTAssertEqual(L10n.dayCount(2, locale: en), "2 days")
        XCTAssertEqual(L10n.text("widget.description", fallback: "x", locale: en), "Cycle time and the shower in progress.")

        let es = Locale(identifier: "es")
        XCTAssertEqual(L10n.text("intent.start.detail", fallback: "x", locale: es), "Empieza a contar el tiempo de la ducha.")
    }

    func testLocaleAwareCurrencyAndUnits() {
        let pt = Locale(identifier: "pt-BR")
        let en = Locale(identifier: "en_US")
        let ptMoney = ShowerbillFormat.currency(12.5, currency: .brl, locale: pt)
        let enMoney = ShowerbillFormat.currency(12.5, currency: .brl, locale: en)
        XCTAssertTrue(ptMoney.contains("12,50"), ptMoney)
        XCTAssertTrue(ptMoney.contains("R$"), ptMoney)
        XCTAssertFalse(ptMoney.contains("BRL"), ptMoney)
        XCTAssertTrue(enMoney.contains("12.50"), enMoney)
        XCTAssertTrue(enMoney.contains("R$"), enMoney)
        XCTAssertFalse(enMoney.contains("BRL"), enMoney)
        XCTAssertEqual(AppCurrency.brl.symbol, "R$")
        XCTAssertNotEqual(ptMoney, enMoney)

        let ptSpoken = ShowerbillFormat.spoken(90, locale: pt)
        let enSpoken = ShowerbillFormat.spoken(90, locale: en)
        XCTAssertFalse(ptSpoken.isEmpty)
        XCTAssertFalse(enSpoken.isEmpty)
        XCTAssertNotEqual(ptSpoken, enSpoken)

        let watts = ShowerbillFormat.watts(5500, locale: pt)
        XCTAssertTrue(watts.localizedCaseInsensitiveContains("w"))
        let minute = ShowerbillFormat.unitSymbol(UnitDuration.minutes, locale: en)
        XCTAssertFalse(minute.isEmpty)
    }

    func testBRLSymbolAcrossLocales() {
        for identifier in ["es", "en", "ja", "de", "fr", "zh-Hans"] {
            let text = ShowerbillFormat.currency(0.93, currency: .brl, locale: Locale(identifier: identifier))
            XCTAssertTrue(text.contains("R$"), "\(identifier): \(text)")
            XCTAssertFalse(text.contains("BRL"), "\(identifier): \(text)")
        }
        let spanish = ShowerbillFormat.currency(0.93, currency: .brl, locale: Locale(identifier: "es"))
        XCTAssertTrue(spanish.contains("0,93"), spanish)
    }

    func testMoneyFormatPerCurrency() {
        let english = Locale(identifier: "en_US")
        let brazil = Locale(identifier: "pt_BR")
        let symbols: [(AppCurrency, String)] = [
            (.brl, "R$"),
            (.usd, "US$"),
            (.eur, "€"),
            (.cny, "CN¥"),
            (.gbp, "£"),
            (.jpy, "¥"),
        ]
        for (currency, symbol) in symbols {
            let text = MoneyFormat.string(1234.5, currency: currency, locale: english)
            XCTAssertTrue(text.contains(symbol), "\(currency): \(text)")
            XCTAssertFalse(text.contains(currency.rawValue), "\(currency): \(text)")
            let grouped = MoneyFormat.string(1234.5, currency: currency == .jpy ? .usd : currency, locale: brazil)
            if currency != .jpy {
                XCTAssertTrue(grouped.contains("1.234,50"), "\(currency): \(grouped)")
            }
        }
        let yen = MoneyFormat.string(12.5, currency: .jpy, locale: english)
        XCTAssertTrue(yen.contains("¥"), yen)
        XCTAssertTrue(yen.contains("13"), yen)
        XCTAssertFalse(yen.contains("12.5"), yen)
        XCTAssertFalse(yen.contains(".50"), yen)
        let yuan = MoneyFormat.string(12.5, currency: .cny, locale: english)
        XCTAssertTrue(yuan.contains("CN¥"), yuan)
        XCTAssertFalse(yuan.contains("CNY"), yuan)
    }

    func testCurrencyPreference() {
        XCTAssertEqual(AppCurrency.preferred(for: Locale(identifier: "pt_BR")), .brl)
        XCTAssertEqual(AppCurrency.preferred(for: Locale(identifier: "en_US")), .usd)
        XCTAssertEqual(AppCurrency.preferred(for: Locale(identifier: "fr_FR")), .eur)
        XCTAssertEqual(AppCurrency.preferred(for: Locale(identifier: "de_DE")), .eur)
        XCTAssertEqual(AppCurrency.preferred(for: Locale(identifier: "ja_JP")), .jpy)
        XCTAssertEqual(AppCurrency.preferred(for: Locale(identifier: "zh_CN")), .cny)
        XCTAssertEqual(AppCurrency.preferred(for: Locale(identifier: "en_GB")), .gbp)
        XCTAssertEqual(AppCurrency.preferred(for: Locale(identifier: "en_IN")), .brl)
        XCTAssertEqual(AppCurrency.preferred(for: Locale(identifier: "es_MX")), .brl)
    }

    func testLegacySettingsSnapshotDefaultsCurrencyToBRL() throws {
        var snapshot = SettingsSnapshot.standard
        snapshot.currency = .usd
        let data = try JSONEncoder().encode(snapshot)
        var object = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        object.removeValue(forKey: "currency")
        let stripped = try JSONSerialization.data(withJSONObject: object)
        let decoded = try JSONDecoder().decode(SettingsSnapshot.self, from: stripped)
        XCTAssertEqual(decoded.currency, .brl)
        XCTAssertEqual(decoded.pricePerKWh, snapshot.pricePerKWh, accuracy: 0.000_001)
    }

    func testBudgetRemaining() {
        XCTAssertNil(CycleBudget.status(spent: 10, target: 0))
        XCTAssertNil(CycleBudget.status(spent: 10, target: -5))
        let under = CycleBudget.status(spent: 30, target: 100)
        XCTAssertEqual(under?.remaining ?? -1, 70, accuracy: 0.001)
        XCTAssertEqual(under?.fraction ?? -1, 0.3, accuracy: 0.001)
        XCTAssertEqual(under?.spent ?? -1, 30, accuracy: 0.001)
        let over = CycleBudget.status(spent: 120, target: 100)
        XCTAssertEqual(over?.remaining ?? 0, -20, accuracy: 0.001)
        XCTAssertEqual(over?.fraction ?? 0, 1, accuracy: 0.001)
        let negativeSpent = CycleBudget.status(spent: -4, target: 10)
        XCTAssertEqual(negativeSpent?.spent ?? -1, 0, accuracy: 0.001)
        XCTAssertEqual(negativeSpent?.remaining ?? 0, 10, accuracy: 0.001)
    }

    func testProgressTowardAverage() {
        let done = shower(day: 2, minutes: 8, complete: true)
        let open = shower(day: 3, minutes: 20, complete: false)
        XCTAssertEqual(ShowerPace.averageDuration(of: [done, open]) ?? -1, 480, accuracy: 0.001)
        XCTAssertNil(ShowerPace.averageDuration(of: [open]))
        XCTAssertNil(ShowerPace.progress(elapsed: 60, average: 0))
        XCTAssertEqual(ShowerPace.progress(elapsed: 240, average: 480) ?? -1, 0.5, accuracy: 0.001)
        XCTAssertEqual(ShowerPace.progress(elapsed: 900, average: 480) ?? -1, 1, accuracy: 0.001)
        XCTAssertEqual(ShowerPace.progress(elapsed: -10, average: 480) ?? -1, 0, accuracy: 0.001)
    }

    func testProgressLevel() {
        XCTAssertEqual(ProgressLevel.level(completedShowers: 0), 1)
        XCTAssertEqual(ProgressLevel.progress(completedShowers: 0), 0, accuracy: 0.001)
        XCTAssertEqual(ProgressLevel.percent(completedShowers: 0), 0)
        XCTAssertEqual(ProgressLevel.level(completedShowers: 4), 1)
        XCTAssertEqual(ProgressLevel.progress(completedShowers: 4), 0.8, accuracy: 0.001)
        XCTAssertEqual(ProgressLevel.percent(completedShowers: 4), 80)
        XCTAssertEqual(ProgressLevel.level(completedShowers: 5), 2)
        XCTAssertEqual(ProgressLevel.percent(completedShowers: 5), 0)
        XCTAssertEqual(ProgressLevel.level(completedShowers: 7), 2)
        XCTAssertEqual(ProgressLevel.percent(completedShowers: 7), 40)
        XCTAssertEqual(ProgressLevel.level(completedShowers: -3), 1)
    }

    func testTimeSavedVersusUsual() {
        let usualA = shower(day: 1, minutes: 10, complete: true)
        let usualB = shower(day: 2, minutes: 10, complete: true)
        let shorter = shower(day: 3, minutes: 6, complete: true)
        let longer = shower(day: 4, minutes: 12, complete: true)
        XCTAssertEqual(TimeSaved.versusUsual(in: [shorter], baseline: [usualA, usualB]) ?? -1, 240, accuracy: 0.001)
        XCTAssertEqual(TimeSaved.versusUsual(in: [longer], baseline: [usualA, usualB]) ?? -1, 0, accuracy: 0.001)
        XCTAssertNil(TimeSaved.versusUsual(in: [shorter], baseline: [usualA]))
        XCTAssertNil(TimeSaved.versusUsual(in: [], baseline: [usualA, usualB]))
    }

    func testTrailingWindowAndWeekMarks() {
        calendar.firstWeekday = 1
        let now = date(2026, 3, 18, hour: 15)
        let window = StatsEngine.trailingDays(7, now: now, calendar: calendar)
        XCTAssertTrue(window.contains(now))
        let six = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now))!
        XCTAssertTrue(window.contains(six))
        let seven = calendar.date(byAdding: .day, value: -7, to: calendar.startOfDay(for: now))!
        XCTAssertFalse(window.contains(seven.addingTimeInterval(3_600)))
        let todayShower = shower(on: now, minutes: 5, complete: true)
        let earlier = calendar.date(byAdding: .day, value: -2, to: now)!
        let earlierShower = shower(on: earlier, minutes: 5, complete: true)
        let marks = WeekStreak.marks(showers: [todayShower, earlierShower], now: now, calendar: calendar)
        XCTAssertEqual(marks.count, 7)
        XCTAssertEqual(marks.filter(\.isToday).count, 1)
        XCTAssertEqual(marks.first { calendar.isDate($0.date, inSameDayAs: now) }?.hasShower, true)
        XCTAssertEqual(marks.first { calendar.isDate($0.date, inSameDayAs: earlier) }?.hasShower, true)
    }

    func testLegacySettingsSnapshotDefaultsBudgetToZero() throws {
        var snapshot = SettingsSnapshot.standard
        snapshot.cycleBudget = 40
        let data = try JSONEncoder().encode(snapshot)
        var object = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        object.removeValue(forKey: "cycleBudget")
        let stripped = try JSONSerialization.data(withJSONObject: object)
        let decoded = try JSONDecoder().decode(SettingsSnapshot.self, from: stripped)
        XCTAssertEqual(decoded.cycleBudget, 0, accuracy: 0.001)
        let kept = try JSONDecoder().decode(SettingsSnapshot.self, from: data)
        XCTAssertEqual(kept.cycleBudget, 40, accuracy: 0.001)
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
