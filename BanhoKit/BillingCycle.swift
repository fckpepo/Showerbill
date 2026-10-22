import Foundation

public struct BillingCycle: Equatable, Sendable, Identifiable {
    public var start: Date
    public var end: Date

    public var id: Date { start }

    public init(start: Date, end: Date) {
        self.start = start
        self.end = end
    }

    public func contains(_ date: Date) -> Bool {
        date >= start && date < end
    }

    public static func containing(_ date: Date, resetDay: Int, calendar: Calendar) -> BillingCycle {
        let start = cycleStart(containing: date, resetDay: resetDay, calendar: calendar)
        let end = nextStart(after: start, resetDay: resetDay, calendar: calendar)
        return BillingCycle(start: start, end: end)
    }

    /// Ciclos consecutivos, do mais antigo ao mais recente, terminando no ciclo que contém `date`.
    public static func recent(
        _ count: Int,
        containing date: Date,
        resetDay: Int,
        calendar: Calendar
    ) -> [BillingCycle] {
        guard count > 0 else { return [] }
        var cycles: [BillingCycle] = []
        var cursor = date
        for _ in 0..<count {
            let cycle = containing(cursor, resetDay: resetDay, calendar: calendar)
            cycles.append(cycle)
            cursor = cycle.start.addingTimeInterval(-1)
        }
        return cycles.reversed()
    }

    static func clampedDay(_ resetDay: Int, monthAnchor: Date, calendar: Calendar) -> Int {
        let requested = min(max(resetDay, 1), 31)
        let range = calendar.range(of: .day, in: .month, for: monthAnchor) ?? (1..<29)
        return min(requested, range.count)
    }

    static func cycleStart(containing date: Date, resetDay: Int, calendar: Calendar) -> Date {
        let day = calendar.component(.day, from: date)
        let thisMonth = startOfMonth(date, calendar: calendar)
        let thisDay = clampedDay(resetDay, monthAnchor: thisMonth, calendar: calendar)
        if day >= thisDay {
            return dateOn(thisMonth, day: thisDay, calendar: calendar)
        }
        let previous = calendar.date(byAdding: .month, value: -1, to: thisMonth) ?? thisMonth
        let previousDay = clampedDay(resetDay, monthAnchor: previous, calendar: calendar)
        return dateOn(previous, day: previousDay, calendar: calendar)
    }

    static func nextStart(after start: Date, resetDay: Int, calendar: Calendar) -> Date {
        let thisMonth = startOfMonth(start, calendar: calendar)
        guard let nextMonth = calendar.date(byAdding: .month, value: 1, to: thisMonth) else {
            return calendar.date(byAdding: .month, value: 1, to: start) ?? start
        }
        let day = clampedDay(resetDay, monthAnchor: nextMonth, calendar: calendar)
        return dateOn(nextMonth, day: day, calendar: calendar)
    }

    static func startOfMonth(_ date: Date, calendar: Calendar) -> Date {
        let parts = calendar.dateComponents([.year, .month], from: date)
        return calendar.date(from: parts) ?? date
    }

    static func dateOn(_ monthAnchor: Date, day: Int, calendar: Calendar) -> Date {
        var parts = calendar.dateComponents([.year, .month], from: monthAnchor)
        parts.day = day
        parts.hour = 0
        parts.minute = 0
        parts.second = 0
        return calendar.date(from: parts) ?? monthAnchor
    }
}
