import Foundation

public struct ShowerSummary: Equatable, Sendable, Identifiable {
    public var id: UUID
    public var startedAt: Date
    public var endedAt: Date?
    public var duration: TimeInterval
    public var energyCost: Double
    public var waterCost: Double
    public var preset: ElectricPreset
    public var heat: HeatKind
    public var isComplete: Bool

    public var totalCost: Double { energyCost + waterCost }

    public init(
        id: UUID,
        startedAt: Date,
        endedAt: Date?,
        duration: TimeInterval,
        energyCost: Double,
        waterCost: Double,
        preset: ElectricPreset,
        heat: HeatKind,
        isComplete: Bool
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.duration = duration
        self.energyCost = energyCost
        self.waterCost = waterCost
        self.preset = preset
        self.heat = heat
        self.isComplete = isComplete
    }
}

public struct CycleStats: Equatable, Sendable {
    public var cycle: BillingCycle
    public var showerCount: Int
    public var completedCount: Int
    public var totalDuration: TimeInterval
    public var totalCost: Double
    public var averageDuration: TimeInterval
    public var averageCost: Double
    public var longest: ShowerSummary?
    public var shortest: ShowerSummary?
    public var completed: [ShowerSummary]

    public init(
        cycle: BillingCycle,
        showerCount: Int,
        completedCount: Int,
        totalDuration: TimeInterval,
        totalCost: Double,
        averageDuration: TimeInterval,
        averageCost: Double,
        longest: ShowerSummary?,
        shortest: ShowerSummary?,
        completed: [ShowerSummary]
    ) {
        self.cycle = cycle
        self.showerCount = showerCount
        self.completedCount = completedCount
        self.totalDuration = totalDuration
        self.totalCost = totalCost
        self.averageDuration = averageDuration
        self.averageCost = averageCost
        self.longest = longest
        self.shortest = shortest
        self.completed = completed
    }
}

public struct DayBucket: Equatable, Sendable, Identifiable {
    public var day: Date
    public var duration: TimeInterval
    public var cost: Double

    public var id: Date { day }

    public init(day: Date, duration: TimeInterval, cost: Double) {
        self.day = day
        self.duration = duration
        self.cost = cost
    }
}

public enum StatsEngine {
    public static func stats(showers: [ShowerSummary], cycle: BillingCycle) -> CycleStats {
        let inside = showers
            .filter { cycle.contains($0.startedAt) }
            .sorted { $0.startedAt < $1.startedAt }
        let completed = inside.filter(\.isComplete)
        let totalDuration = inside.reduce(0) { $0 + max(0, $1.duration) }
        let totalCost = inside.reduce(0) { $0 + max(0, $1.totalCost) }
        let completedDuration = completed.reduce(0) { $0 + max(0, $1.duration) }
        let completedCost = completed.reduce(0) { $0 + max(0, $1.totalCost) }
        let completedCount = completed.count
        return CycleStats(
            cycle: cycle,
            showerCount: inside.count,
            completedCount: completedCount,
            totalDuration: totalDuration,
            totalCost: totalCost,
            averageDuration: completedCount == 0 ? 0 : completedDuration / Double(completedCount),
            averageCost: completedCount == 0 ? 0 : completedCost / Double(completedCount),
            longest: completed.max { $0.duration < $1.duration },
            shortest: completed.min { $0.duration < $1.duration },
            completed: completed
        )
    }

    public static func dailyBuckets(
        showers: [ShowerSummary],
        cycle: BillingCycle,
        now: Date,
        calendar: Calendar
    ) -> [DayBucket] {
        let cycleEnd = cycle.end.addingTimeInterval(-1)
        let last = min(now, cycleEnd)
        guard last >= cycle.start else { return [] }
        var buckets: [DayBucket] = []
        var day = calendar.startOfDay(for: cycle.start)
        let lastDay = calendar.startOfDay(for: last)
        while day <= lastDay {
            let next = calendar.date(byAdding: .day, value: 1, to: day) ?? day.addingTimeInterval(86400)
            let matches = showers.filter { shower in
                cycle.contains(shower.startedAt) && shower.startedAt >= day && shower.startedAt < next
            }
            let duration = matches.reduce(0) { $0 + max(0, $1.duration) }
            let cost = matches.reduce(0) { $0 + max(0, $1.totalCost) }
            buckets.append(DayBucket(day: day, duration: duration, cost: cost))
            day = next
            if buckets.count > 62 { break }
        }
        return buckets
    }

    /// A half-open window of `days` calendar days ending today.
    public static func trailingDays(_ days: Int, now: Date, calendar: Calendar) -> BillingCycle {
        let count = max(1, days)
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -(count - 1), to: today) ?? today
        let end = calendar.date(byAdding: .day, value: 1, to: today) ?? today.addingTimeInterval(86_400)
        return BillingCycle(start: start, end: end)
    }
}

/// How far the current shower is toward the person's usual duration.
public enum ShowerPace {
    /// Mean duration of completed showers. Open showers are left out. Nil when none qualify.
    public static func averageDuration(of showers: [ShowerSummary]) -> TimeInterval? {
        let completed = showers.filter { $0.isComplete && $0.duration.isFinite && $0.duration > 0 }
        guard !completed.isEmpty else { return nil }
        let total = completed.reduce(0) { $0 + $1.duration }
        return total / Double(completed.count)
    }

    /// 0...1, capped once `elapsed` passes `average`. Nil when there is no positive average.
    public static func progress(elapsed: TimeInterval, average: TimeInterval) -> Double? {
        guard average.isFinite, average > 0 else { return nil }
        let safe = elapsed.isFinite ? max(0, elapsed) : 0
        return min(1, safe / average)
    }
}

/// Optional cycle cost target. A target of zero means no budget is set.
public struct CycleBudgetStatus: Equatable, Sendable {
    public var spent: Double
    public var target: Double
    /// Target minus spent. Negative once the cycle is past the target.
    public var remaining: Double
    /// 0...1 for a ring. Spending past the target stays full.
    public var fraction: Double

    public init(spent: Double, target: Double, remaining: Double, fraction: Double) {
        self.spent = spent
        self.target = target
        self.remaining = remaining
        self.fraction = fraction
    }
}

public enum CycleBudget {
    public static func status(spent: Double, target: Double) -> CycleBudgetStatus? {
        guard target.isFinite, target > 0 else { return nil }
        let safeSpent = spent.isFinite ? max(0, spent) : 0
        return CycleBudgetStatus(
            spent: safeSpent,
            target: target,
            remaining: target - safeSpent,
            fraction: min(1, safeSpent / target)
        )
    }
}

/// One level every five completed showers. The bar is the climb toward the next level.
public enum ProgressLevel {
    public static let showersPerLevel = 5

    public static func level(completedShowers: Int) -> Int {
        max(0, completedShowers) / showersPerLevel + 1
    }

    public static func progress(completedShowers: Int) -> Double {
        Double(max(0, completedShowers) % showersPerLevel) / Double(showersPerLevel)
    }

    public static func percent(completedShowers: Int) -> Int {
        Int((progress(completedShowers: completedShowers) * 100).rounded())
    }
}

/// Minutes finished showers beat a baseline average, summed. Nil until that comparison exists.
public enum TimeSaved {
    public static func versusUsual(in cycleShowers: [ShowerSummary], baseline: [ShowerSummary]) -> TimeInterval? {
        let usual = baseline.filter { $0.isComplete && $0.duration.isFinite && $0.duration > 0 }
        guard usual.count >= 2 else { return nil }
        let average = usual.reduce(0) { $0 + $1.duration } / Double(usual.count)
        guard average > 0 else { return nil }
        let finished = cycleShowers.filter { $0.isComplete && $0.duration.isFinite && $0.duration >= 0 }
        guard !finished.isEmpty else { return nil }
        return finished.reduce(0) { $0 + max(0, average - $1.duration) }
    }
}

public struct WeekDayMark: Equatable, Sendable, Identifiable {
    public var date: Date
    public var symbol: String
    public var hasShower: Bool
    public var isToday: Bool

    public var id: Date { date }

    public init(date: Date, symbol: String, hasShower: Bool, isToday: Bool) {
        self.date = date
        self.symbol = symbol
        self.hasShower = hasShower
        self.isToday = isToday
    }
}

public enum WeekStreak {
    /// Seven days of the calendar week that contains `now`, starting on `calendar.firstWeekday`.
    public static func marks(showers: [ShowerSummary], now: Date, calendar: Calendar) -> [WeekDayMark] {
        let today = calendar.startOfDay(for: now)
        let weekday = calendar.component(.weekday, from: today)
        let delta = (weekday - calendar.firstWeekday + 7) % 7
        guard let start = calendar.date(byAdding: .day, value: -delta, to: today) else { return [] }
        let days = Set(showers.map { calendar.startOfDay(for: $0.startedAt) })
        let symbols = calendar.veryShortWeekdaySymbols
        return (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
            let index = calendar.component(.weekday, from: date) - 1
            let symbol = symbols.indices.contains(index) ? symbols[index] : ""
            return WeekDayMark(
                date: date,
                symbol: symbol,
                hasShower: days.contains(date),
                isToday: calendar.isDate(date, inSameDayAs: today)
            )
        }
    }
}
