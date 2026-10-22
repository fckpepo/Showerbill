import Charts
import SwiftUI
import BanhoKit

struct StatsView: View {
    @Environment(ShowerController.self) private var controller
    @State private var metric: Metric = .time

    private enum Metric: String, CaseIterable, Identifiable {
        case time
        case cost
        var id: String { rawValue }
        var title: String { self == .time ? L10n.time : L10n.cost }
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            content(now: context.date)
        }
        .navigationTitle(L10n.stats)
        .banhoScrollToolbar()
    }

    private func content(now: Date) -> some View {
        let calendar = Calendar.current
        let resetDay = controller.settings.billingResetDay
        let summaries = controller.summaries(now: now)
        let cycles = BillingCycle.recent(6, containing: now, resetDay: resetDay, calendar: calendar)
        let current = cycles.last ?? BillingCycle.containing(now, resetDay: resetDay, calendar: calendar)
        let currentStats = StatsEngine.stats(showers: summaries, cycle: current)
        let buckets = StatsEngine.dailyBuckets(
            showers: summaries,
            cycle: current,
            now: now,
            calendar: calendar
        )

        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(BanhoFormat.cycleSpan(current, calendar: calendar))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                averages(currentStats)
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

    private func averages(_ stats: CycleStats) -> some View {
        HStack(spacing: 12) {
            statTile(L10n.averageDuration, BanhoFormat.clock(stats.averageDuration))
            statTile(L10n.averageCost, BanhoFormat.currency(stats.averageCost, currency: controller.settings.currency))
            statTile(L10n.thisCycle, L10n.showerCount(stats.showerCount))
        }
    }

    private func statTile(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Text(value)
                .font(.headline)
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(alignment: .center) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        }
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
        .chartYAxisLabel(metric == .time ? BanhoFormat.unitSymbol(UnitDuration.minutes) : controller.settings.currency.symbol)
    }

    private func cycleRow(_ cycle: BillingCycle, summaries: [ShowerSummary], now: Date) -> some View {
        let stats = StatsEngine.stats(showers: summaries, cycle: cycle)
        let isCurrent = cycle.contains(now)
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(BanhoFormat.cycleSpan(cycle, calendar: .current))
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
            Text("\(L10n.showerCount(stats.showerCount)) · \(BanhoFormat.clock(stats.totalDuration)) · \(BanhoFormat.currency(stats.totalCost, currency: controller.settings.currency))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
    }
}
