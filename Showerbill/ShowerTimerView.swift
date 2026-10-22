import SwiftUI
import ShowerbillKit

struct ShowerTimerView: View {
    @Environment(ShowerController.self) private var controller
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            timerContent(now: context.date)
        }
        .navigationTitle(L10n.appName)
        .showerbillScrollToolbar()
    }

    private func timerContent(now: Date) -> some View {
        let active = controller.active
        let summaries = controller.summaries(now: now)
        let cycle = BillingCycle.containing(
            now,
            resetDay: controller.settings.billingResetDay,
            calendar: .current
        )
        let stats = StatsEngine.stats(showers: summaries, cycle: cycle)
        let elapsed = active.map { now.timeIntervalSince($0.startedAt) } ?? 0
        let live = active?.summary(now: now)

        let average = ShowerPace.averageDuration(of: summaries)
        let currency = controller.settings.currency
        let budget = CycleBudget.status(spent: stats.totalCost, target: controller.settings.cycleBudget)

        return ScrollView {
            VStack(spacing: 28) {
                if controller.usingMemoryStore {
                    Text(L10n.storeWarning)
                        .font(.footnote)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if let active, let live {
                    runningHeader(active: active, live: live, elapsed: elapsed, average: average)
                } else {
                    idleHeader
                }

                CycleCostHero(
                    spent: stats.totalCost,
                    status: budget,
                    currency: currency,
                    showerCount: stats.showerCount,
                    duration: stats.totalDuration
                )

                if controller.settings.heat == .electric, active == nil {
                    PresetGlassPicker(
                        selection: controller.settings.preset,
                        watts: { controller.settings.snapshot().watts(for: $0) },
                        reduceMotion: reduceMotion
                    ) { preset in
                        controller.settings.preset = preset
                        controller.persistSettings()
                    }
                }
                actionButton(isRunning: active != nil)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }

    private var idleHeader: some View {
        VStack(spacing: 8) {
            Image(systemName: "drop.fill")
                .font(.system(size: 36))
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            Text(L10n.idleTitle)
                .font(.title3.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
    }

    private func runningHeader(
        active: ShowerRecord,
        live: ShowerSummary,
        elapsed: TimeInterval,
        average: TimeInterval?
    ) -> some View {
        let currency = controller.settings.currency
        let started = active.startedAt.formatted(date: .omitted, time: .shortened)
        return VStack(spacing: 12) {
            Text(ShowerbillFormat.clock(elapsed))
                .font(.system(size: 72, weight: .medium, design: .monospaced))
                .monospacedDigit()
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .accessibilityLabel(L10n.time)
                .accessibilityValue(ShowerbillFormat.spoken(elapsed))

            if let average, let progress = ShowerPace.progress(elapsed: elapsed, average: average) {
                VStack(alignment: .leading, spacing: 6) {
                    PaceBar(progress: progress)
                    HStack {
                        Text(L10n.averageCaption(ShowerbillFormat.shortMinutes(average)))
                        Spacer(minLength: 8)
                        Text(L10n.startedAt(started))
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
            } else {
                Text(L10n.startedAt(started))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 2) {
                Text(L10n.showerCost)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(ShowerbillFormat.currency(live.totalCost, currency: currency))
                    .font(.title2.weight(.semibold))
                    .monospacedDigit()
                Text(L10n.estimate)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text("\(L10n.presetTitle(active.preset)) · \(ShowerbillFormat.watts(active.watts))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func actionButton(isRunning: Bool) -> some View {
        Button {
            if isRunning {
                controller.stop()
            } else {
                controller.start()
            }
        } label: {
            Label(
                isRunning ? L10n.stopShower : L10n.startShower,
                systemImage: isRunning ? "stop.fill" : "play.fill"
            )
            .frame(maxWidth: .infinity)
        }
        .showerbillGlassButton(prominent: true)
        .controlSize(.extraLarge)
        .tint(isRunning ? Color.red : Color.accentColor)
        .accessibilityIdentifier(isRunning ? "showerbill.stop" : "showerbill.start")
    }
}

private struct PaceBar: View {
    var progress: Double

    var body: some View {
        Capsule()
            .fill(Color.primary.opacity(0.12))
            .frame(height: 6)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(Color.accentColor)
                        .frame(width: proxy.size.width * CGFloat(min(1, max(0, progress))))
                }
            }
            .clipShape(Capsule())
            .accessibilityHidden(true)
    }
}

private struct CycleCostHero: View {
    var spent: Double
    var status: CycleBudgetStatus?
    var currency: AppCurrency
    var showerCount: Int
    var duration: TimeInterval

    var body: some View {
        VStack(spacing: 12) {
            if let status {
                HStack(alignment: .center, spacing: 8) {
                    budgetSide(L10n.remaining, ShowerbillFormat.currency(status.remaining, currency: currency))
                    ring(status)
                    budgetSide(L10n.target, ShowerbillFormat.currency(status.target, currency: currency))
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(L10n.thisCycle)
                .accessibilityValue(
                    "\(ShowerbillFormat.currency(status.spent, currency: currency)), \(L10n.remaining) \(ShowerbillFormat.currency(status.remaining, currency: currency)), \(L10n.target) \(ShowerbillFormat.currency(status.target, currency: currency))"
                )
            } else {
                VStack(spacing: 6) {
                    Text(L10n.thisCycle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(ShowerbillFormat.currency(spent, currency: currency))
                        .font(.system(size: 44, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text(L10n.budgetPrompt)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            Text("\(L10n.showerCount(showerCount)) · \(ShowerbillFormat.clock(duration))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()
            Text(L10n.estimate)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func ring(_ status: CycleBudgetStatus) -> some View {
        ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.12), lineWidth: 10)
            Circle()
                .trim(from: 0, to: status.fraction)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(ShowerbillFormat.currency(status.spent, currency: currency))
                .font(.title3.weight(.semibold))
                .monospacedDigit()
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .padding(.horizontal, 12)
        }
        .frame(width: 132, height: 132)
        .accessibilityHidden(true)
    }

    private func budgetSide(_ title: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct PresetGlassPicker: View {
    var selection: ElectricPreset
    var watts: (ElectricPreset) -> Double
    var reduceMotion: Bool
    var onSelect: (ElectricPreset) -> Void

    var body: some View {
        ShowerbillGlassGroup(spacing: 8) {
            HStack(spacing: 12) {
                ForEach(ElectricPreset.allCases) { preset in
                    let isSelected = preset == selection
                    Button {
                        guard preset != selection else { return }
                        if reduceMotion {
                            onSelect(preset)
                        } else {
                            withAnimation(.spring(duration: 0.35)) {
                                onSelect(preset)
                            }
                        }
                    } label: {
                        VStack(spacing: 2) {
                            Text(L10n.presetTitle(preset))
                                .font(.subheadline.weight(isSelected ? .bold : .semibold))
                            Text(ShowerbillFormat.watts(watts(preset)))
                                .font(.caption)
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 6)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .showerbillGlass(in: Capsule(), interactive: true)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}
