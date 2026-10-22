import SwiftUI
import BanhoKit

struct ShowerTimerView: View {
    @Environment(ShowerController.self) private var controller
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            timerContent(now: context.date)
        }
        .navigationTitle(L10n.appName)
        .banhoScrollToolbar()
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

        return ScrollView {
            VStack(spacing: 28) {
                if controller.usingMemoryStore {
                    Text(L10n.storeWarning)
                        .font(.footnote)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if let active, let live {
                    runningHeader(active: active, live: live, elapsed: elapsed)
                } else {
                    idleHeader
                }

                cycleCard(stats: stats)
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
                .font(.system(size: 44))
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            Text(L10n.idleTitle)
                .font(.title2.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }

    private func runningHeader(active: ShowerRecord, live: ShowerSummary, elapsed: TimeInterval) -> some View {
        VStack(spacing: 8) {
            Text(BanhoFormat.clock(elapsed))
                .font(.system(size: 68, weight: .medium, design: .monospaced))
                .monospacedDigit()
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .accessibilityLabel(L10n.time)
                .accessibilityValue(BanhoFormat.spoken(elapsed))
            Text(L10n.showerCost)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(BanhoFormat.currency(live.totalCost, currency: controller.settings.currency))
                .font(.title.weight(.semibold))
                .monospacedDigit()
            Text(L10n.estimate)
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("\(L10n.presetTitle(active.preset)) · \(BanhoFormat.watts(active.watts))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func cycleCard(stats: CycleStats) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L10n.thisCycle)
                .font(.headline)
            HStack {
                metric(L10n.time, BanhoFormat.clock(stats.totalDuration))
                Spacer()
                metric(L10n.cost, BanhoFormat.currency(stats.totalCost, currency: controller.settings.currency))
            }
            Text(L10n.showerCount(stats.showerCount))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(L10n.estimate)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .center) {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        }
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.semibold))
                .monospacedDigit()
        }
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
        .banhoGlassButton(prominent: true)
        .controlSize(.extraLarge)
        .tint(isRunning ? Color.red : Color.accentColor)
        .accessibilityIdentifier(isRunning ? "banho.stop" : "banho.start")
    }
}

private struct PresetGlassPicker: View {
    var selection: ElectricPreset
    var watts: (ElectricPreset) -> Double
    var reduceMotion: Bool
    var onSelect: (ElectricPreset) -> Void

    var body: some View {
        BanhoGlassGroup(spacing: 8) {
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
                            Text(BanhoFormat.watts(watts(preset)))
                                .font(.caption)
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 6)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .banhoGlass(in: Capsule(), interactive: true)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}
