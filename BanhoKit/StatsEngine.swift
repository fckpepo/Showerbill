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
}
