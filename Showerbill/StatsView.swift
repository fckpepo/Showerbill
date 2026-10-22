import Charts
import SwiftUI
import ShowerbillKit

struct StatsView: View {
    @Environment(ShowerController.self) private var controller
    @State private var metric: Metric = .time
    @State private var range: RangeChoice = .cycle

    private enum Metric: String, CaseIterable, Identifiable {
        case time
        case cost
        var id: String { rawValue }
        var title: String { self == .time ? L10n.time : L10n.cost }
    }

    private enum RangeChoice: String, CaseIterable, Identifiable {
        case cycle
        case week
        case month
        var id: String { rawValue }
        var title: String {
            switch self {
            case .cycle: L10n.rangeCycle
            case .week: L10n.rangeWeek
            case .month: L10n.rangeMonth
            }
        }
        var dayCount: Int? {
            switch self {
            case .cycle: nil
            case .week: 7
            case .month: 30
            }
        }
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            content(now: context.date)
        }
        .navigationTitle(L10n.stats)
        .showerbillScrollToolbar()
    }

    private func content(now: Date) -> some View {
        let calendar = Calendar.current
        let resetDay = controller.settings.billingResetDay
        let summaries = controller.summaries(now: now)
        let cycles = BillingCycle.recent(6, containing: now, resetDay: resetDay, calendar: calendar)
        let current = cycles.last ?? BillingCycle.containing(now, resetDay: resetDay, calendar: calendar)
        let window: BillingCycle = {
            if let days = range.dayCount {
                return StatsEngine.trailingDays(days, now: now, calendar: calendar)
            }
            return current
        }()
        let currentStats = StatsEngine.stats(showers: summaries, cycle: window)
        let buckets = StatsEngine.dailyBuckets(
            showers: summaries,
            cycle: window,
            now: now,
            calendar: calendar
        )
        let marks = WeekStreak.marks(showers: summaries, now: now, calendar: calendar)

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                weekDots(marks)
                Picker(L10n.stats, selection: $range) {
                    ForEach(RangeChoice.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                Text(range == .cycle ? ShowerbillFormat.cycleSpan(current, calendar: calendar) : range.title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                statStrip(currentStats)
                Picker(L10n.time, selection: $metric) {
                    ForEach(Metric.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                chart(buckets)
                    .frame(height: 200)
                    .accessibilityLabel(L10n.stats)
                    .accessibilityValue(L10n.showerCount(currentStats.completedCount))
                Text(L10n.estimate)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(L10n.averagesNote)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(L10n.history)
                    .font(.title3.weight(.semibold))
                    .padding(.top, 8)
                if cycles.allSatisfy({ StatsEngine.stats(showers: summaries, cycle: $0).showerCount == 0 }) {
                    Text(L10n.emptyCycle)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(cycles.reversed()) { cycle in
                        cycleRow(cycle, summaries: summaries, now: now)
                    }
                }
            }
            .padding(20)
        }
    }

    private func weekDots(_ marks: [WeekDayMark]) -> some View {
        HStack(spacing: 0) {
            ForEach(marks) { mark in
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(mark.hasShower ? Color.accentColor : Color(.tertiarySystemFill))
                            .frame(width: 14, height: 14)
                        if mark.isToday {
                            Circle()
                                .strokeBorder(Color.accentColor, lineWidth: 1.5)
                                .frame(width: 20, height: 20)
                        }
                    }
                    .frame(width: 22, height: 22)
                    Text(mark.symbol)
                        .font(.caption2.weight(mark.isToday ? .bold : .regular))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(mark.date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                .accessibilityValue(mark.hasShower ? L10n.dayWithShower : L10n.dayWithoutShower)
            }
        }
        .padding(.vertical, 4)
    }

    private func statStrip(_ stats: CycleStats) -> some View {
        HStack(spacing: 0) {
            stripCell("clock", L10n.averageDuration, ShowerbillFormat.clock(stats.averageDuration))
            stripDivider
            stripCell(
                "banknote",
                L10n.averageCost,
                ShowerbillFormat.currency(stats.averageCost, currency: controller.settings.currency)
            )
            stripDivider
            stripCell("drop.fill", L10n.showers, stats.showerCount.formatted(.number))
        }
        .padding(.vertical, 12)
        .background(alignment: .center) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        }
    }

    private func stripCell(_ symbol: String, _ title: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.body)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            Text(value)
                .font(.headline)
                .monospacedDigit()
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }

    private var stripDivider: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.08))
            .frame(width: 1, height: 48)
            .accessibilityHidden(true)
    }

    private func chart(_ buckets: [DayBucket]) -> some View {
        Chart(buckets) { bucket in
            BarMark(
                x: .value(L10n.time, bucket.day, unit: .day),
                y: .value(
                    metric.title,
                    metric == .time ? bucket.duration / 60 : bucket.cost
                )
            )
            .foregroundStyle(Color.accentColor)
        }
        .chartYAxisLabel(metric == .time ? ShowerbillFormat.unitSymbol(UnitDuration.minutes) : controller.settings.currency.symbol)
    }

    private func cycleRow(_ cycle: BillingCycle, summaries: [ShowerSummary], now: Date) -> some View {
        let stats = StatsEngine.stats(showers: summaries, cycle: cycle)
        let isCurrent = cycle.contains(now)
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(ShowerbillFormat.cycleSpan(cycle, calendar: .current))
                    .font(.subheadline.weight(.semibold))
                if isCurrent {
                    Text(L10n.currentCycle)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(alignment: .center) {
                            Capsule().fill(Color(.tertiarySystemFill))
                        }
                }
            }
            Text("\(L10n.showerCount(stats.showerCount)) · \(ShowerbillFormat.clock(stats.totalDuration)) · \(ShowerbillFormat.currency(stats.totalCost, currency: controller.settings.currency))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
    }
}
