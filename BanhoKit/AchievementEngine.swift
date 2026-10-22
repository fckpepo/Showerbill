import Foundation

public enum AchievementID {
    public static let first = "first-shower"
    public static let ten = "ten-showers"
    public static let twentyFive = "twenty-five-showers"
    public static let streak3 = "streak-3"
    public static let streak7 = "streak-7"
    public static let quick = "quick-shower"
    public static let underAverage = "under-average"
    public static let longShower = "long-shower"

    public static let all = [first, ten, twentyFive, streak3, streak7, quick, underAverage, longShower]
}

public struct Achievement: Equatable, Sendable, Identifiable {
    public var id: String
    public var symbolName: String
    public var isUnlocked: Bool
    public var progress: Double
    public var current: Int
    public var goal: Int

    public init(
        id: String,
        symbolName: String,
        isUnlocked: Bool,
        progress: Double,
        current: Int,
        goal: Int
    ) {
        self.id = id
        self.symbolName = symbolName
        self.isUnlocked = isUnlocked
        self.progress = progress
        self.current = current
        self.goal = goal
    }
}

public enum ShowerInsight: Equatable, Sendable {
    case faster(percent: Int)
    case slower(percent: Int)
    case longest
    case shortest

    public var text: String {
        switch self {
        case .faster(let percent): L10n.faster(percent: percent)
        case .slower(let percent): L10n.slower(percent: percent)
        case .longest: L10n.longest
        case .shortest: L10n.shortest
        }
    }
}

public enum AchievementEngine {
    public static let quickLimit: TimeInterval = 5 * 60
    public static let longLimit: TimeInterval = 20 * 60

    public static func daySet(showers: [ShowerSummary], calendar: Calendar) -> Set<Date> {
        Set(showers.map { calendar.startOfDay(for: $0.startedAt) })
    }

    public static func bestStreak(showers: [ShowerSummary], calendar: Calendar) -> Int {
        bestStreak(days: daySet(showers: showers, calendar: calendar), calendar: calendar)
    }

    public static func bestStreak(days: Set<Date>, calendar: Calendar) -> Int {
        let sorted = days.sorted()
        guard let first = sorted.first else { return 0 }
        var best = 1
        var run = 1
        var previous = first
        for day in sorted.dropFirst() {
            let delta = calendar.dateComponents([.day], from: previous, to: day).day ?? 0
            if delta == 1 {
                run += 1
                best = max(best, run)
            } else if delta > 1 {
                run = 1
            }
            previous = day
        }
        return best
    }

    public static func currentStreak(showers: [ShowerSummary], now: Date, calendar: Calendar) -> Int {
        currentStreak(days: daySet(showers: showers, calendar: calendar), now: now, calendar: calendar)
    }

    public static func currentStreak(days: Set<Date>, now: Date, calendar: Calendar) -> Int {
        let today = calendar.startOfDay(for: now)
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return 0 }
        let start: Date
        if days.contains(today) {
            start = today
        } else if days.contains(yesterday) {
            start = yesterday
        } else {
            return 0
        }
        var cursor = start
        var count = 0
        while days.contains(cursor) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return count
    }

    public static func insights(for shower: ShowerSummary, in cycleShowers: [ShowerSummary]) -> [ShowerInsight] {
        let completed = cycleShowers.filter(\.isComplete)
        guard shower.isComplete, completed.count >= 2 else { return [] }
        guard let match = completed.first(where: { $0.id == shower.id }) else { return [] }
        let total = completed.reduce(0) { $0 + $1.duration }
        let average = total / Double(completed.count)
        var lines: [ShowerInsight] = []
        if average > 0 {
            let delta = (average - match.duration) / average * 100
            let percent = Int(delta.rounded())
            if match.duration < average, percent >= 10 {
                lines.append(.faster(percent: percent))
            } else if match.duration > average, percent <= -10 {
                lines.append(.slower(percent: abs(percent)))
            }
        }
        let maxDuration = completed.map(\.duration).max() ?? 0
        let minDuration = completed.map(\.duration).min() ?? 0
        let strictlyLonger = completed.contains { $0.duration < maxDuration }
        let strictlyShorter = completed.contains { $0.duration > minDuration }
        if strictlyLonger, match.duration == maxDuration {
            lines.append(.longest)
        }
        if strictlyShorter, match.duration == minDuration {
            lines.append(.shortest)
        }
        return lines
    }

    public static func evaluate(
        showers: [ShowerSummary],
        resetDay: Int,
        now: Date,
        calendar: Calendar
    ) -> [Achievement] {
        let count = showers.count
        let completed = showers.filter(\.isComplete)
        let best = bestStreak(showers: showers, calendar: calendar)
        let quickCount = completed.filter { $0.duration <= quickLimit }.count
        let longCount = completed.filter { $0.duration >= longLimit }.count
        let beatAverage = hasUnderAverage(showers: completed, resetDay: resetDay, calendar: calendar)
        return [
            make(AchievementID.first, symbol: "drop.fill", current: count, goal: 1),
            make(AchievementID.ten, symbol: "drop.fill", current: count, goal: 10),
            make(AchievementID.twentyFive, symbol: "drop.fill", current: count, goal: 25),
            make(AchievementID.streak3, symbol: "calendar", current: best, goal: 3),
            make(AchievementID.streak7, symbol: "calendar", current: best, goal: 7),
            make(AchievementID.quick, symbol: "timer", current: min(quickCount, 1), goal: 1),
            make(AchievementID.underAverage, symbol: "chart.bar.fill", current: beatAverage ? 1 : 0, goal: 1),
            make(AchievementID.longShower, symbol: "clock.fill", current: min(longCount, 1), goal: 1)
        ]
    }

    private static func hasUnderAverage(
        showers: [ShowerSummary],
        resetDay: Int,
        calendar: Calendar
    ) -> Bool {
        let grouped = Dictionary(grouping: showers) {
            BillingCycle.containing($0.startedAt, resetDay: resetDay, calendar: calendar).start
        }
        for group in grouped.values {
            for shower in group where shower.isComplete {
                if insights(for: shower, in: group).contains(where: {
                    if case .faster = $0 { return true }
                    return false
                }) {
                    return true
                }
            }
        }
        return false
    }

    private static func make(_ id: String, symbol: String, current: Int, goal: Int) -> Achievement {
        let safeGoal = max(goal, 1)
        let progress = min(1, Double(max(0, current)) / Double(safeGoal))
        return Achievement(
            id: id,
            symbolName: symbol,
            isUnlocked: current >= goal,
            progress: progress,
            current: current,
            goal: goal
        )
    }
}
