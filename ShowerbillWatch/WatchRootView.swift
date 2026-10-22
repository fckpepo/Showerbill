import SwiftUI
import ShowerbillKit

struct WatchRootView: View {
    @Environment(EntitlementStore.self) private var entitlements

    var body: some View {
        if !entitlements.didCheck && !entitlements.forceUnlocked {
            ProgressView()
        } else if entitlements.hasAccess {
            WatchTimerView()
        } else {
            WatchLockedView()
        }
    }
}

private struct WatchLockedView: View {
    @Environment(EntitlementStore.self) private var entitlements

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .font(.title2)
                Text(L10n.unlockOnIPhone)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                Text(L10n.watchLockedBody)
                    .font(.caption2)
                    .multilineTextAlignment(.center)
                Button(L10n.restore) {
                    Task { await entitlements.restore() }
                }
                .showerbillGlassButton()
                if let error = entitlements.errorMessage {
                    Text(error)
                        .font(.caption2)
                }
            }
            .padding()
        }
    }
}

private struct WatchTimerView: View {
    @Environment(ShowerController.self) private var controller
    @State private var showPresets = false

    var body: some View {
        NavigationStack {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                content(now: context.date)
            }
            .navigationDestination(isPresented: $showPresets) {
                WatchPresetList(selection: controller.settings.preset) { preset in
                    controller.selectPreset(preset)
                    showPresets = false
                }
            }
        }
    }

    private func content(now: Date) -> some View {
        let active = controller.active
        let elapsed = active.map { max(0, now.timeIntervalSince($0.startedAt)) } ?? 0
        let liveCost = active?.summary(now: now).totalCost ?? 0
        let summaries = controller.summaries(now: now)
        let cycle = BillingCycle.containing(
            now,
            resetDay: controller.settings.billingResetDay,
            calendar: .current
        )
        let stats = StatsEngine.stats(showers: summaries, cycle: cycle)
        let average = ShowerPace.averageDuration(of: summaries)
        let progress = average.flatMap { ShowerPace.progress(elapsed: elapsed, average: $0) }

        return ViewThatFits(in: .vertical) {
            face(
                compact: false,
                active: active,
                elapsed: elapsed,
                liveCost: liveCost,
                stats: stats,
                progress: progress,
                average: average
            )
            face(
                compact: true,
                active: active,
                elapsed: elapsed,
                liveCost: liveCost,
                stats: stats,
                progress: progress,
                average: average
            )
        }
        .safeAreaInset(edge: .bottom, spacing: 4) {
            primaryButton(isRunning: active != nil)
                .padding(.horizontal, 4)
        }
    }

    /// Roomier stack first. `ViewThatFits` drops to `compact` on 40–42 mm and in long languages.
    private func face(
        compact: Bool,
        active: ShowerRecord?,
        elapsed: TimeInterval,
        liveCost: Double,
        stats: CycleStats,
        progress: Double?,
        average: TimeInterval?
    ) -> some View {
        VStack(spacing: compact ? 3 : 6) {
            if let active {
                runningBlock(
                    active: active,
                    elapsed: elapsed,
                    liveCost: liveCost,
                    progress: progress,
                    average: average,
                    compact: compact
                )
            } else {
                idleBlock(compact: compact)
            }

            Text("\(L10n.thisCycle) \(ShowerbillFormat.clock(stats.totalDuration))")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            if controller.settings.heat == .electric, active == nil {
                presetButton(compact: compact)
            }

            if !compact {
                Text(L10n.settingsOnIPhone)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func idleBlock(compact: Bool) -> some View {
        if !compact {
            Image(systemName: "drop.fill")
                .font(.body)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
        }
        Text(L10n.idleTitle)
            .font(compact ? .subheadline.weight(.semibold) : .headline)
            .multilineTextAlignment(.center)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }

    private func runningBlock(
        active: ShowerRecord,
        elapsed: TimeInterval,
        liveCost: Double,
        progress: Double?,
        average: TimeInterval?,
        compact: Bool
    ) -> some View {
        VStack(spacing: compact ? 2 : 4) {
            Text(ShowerbillFormat.clock(elapsed))
                .font(.system(size: compact ? 28 : 34, weight: .medium, design: .monospaced))
                .monospacedDigit()
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .accessibilityLabel(L10n.time)
                .accessibilityValue(ShowerbillFormat.spoken(elapsed))
            if let progress, let average {
                WatchPaceBar(progress: progress)
                    .accessibilityLabel(L10n.averageCaption(ShowerbillFormat.shortMinutes(average)))
            }
            Text(ShowerbillFormat.currency(liveCost, currency: controller.settings.currency))
                .font(compact ? .subheadline.weight(.semibold) : .headline)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(L10n.presetTitle(active.preset))
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    private func presetButton(compact: Bool) -> some View {
        let preset = controller.settings.preset
        return Button {
            showPresets = true
        } label: {
            Text(L10n.presetTitle(preset))
                .font(compact ? .subheadline.weight(.semibold) : .headline)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: compact ? 32 : 36)
                .padding(.horizontal, 4)
        }
        .showerbillGlassButton()
        .controlSize(compact ? .small : .regular)
        .accessibilityLabel(L10n.presetTitle(preset))
        .accessibilityHint(L10n.chooseTemperature)
        .accessibilityIdentifier("watch.preset")
    }

    private func primaryButton(isRunning: Bool) -> some View {
        Button {
            if isRunning {
                controller.stop()
            } else {
                controller.start()
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: isRunning ? "stop.fill" : "play.fill")
                    .accessibilityHidden(true)
                Text(isRunning ? L10n.stopShower : L10n.startShower)
                    .lineLimit(1)
                    .minimumScaleFactor(0.45)
            }
            .frame(maxWidth: .infinity)
        }
        .showerbillGlassButton(prominent: true)
        .controlSize(.small)
        .tint(isRunning ? Color.red : Color.accentColor)
        .accessibilityIdentifier(isRunning ? "showerbill.stop" : "showerbill.start")
    }
}

private struct WatchPaceBar: View {
    var progress: Double

    var body: some View {
        Capsule()
            .fill(Color.primary.opacity(0.15))
            .frame(height: 4)
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(Color.accentColor)
                    .scaleEffect(x: max(0.001, progress), y: 1, anchor: .leading)
            }
            .clipShape(Capsule())
    }
}

private struct WatchPresetList: View {
    var selection: ElectricPreset
    var onSelect: (ElectricPreset) -> Void

    var body: some View {
        // The button stays unmodified. watchOS only delivers the row tap when
        // the list itself owns the button style; `.plain` on the button swallows it.
        List {
            ForEach(ElectricPreset.allCases) { preset in
                Button {
                    onSelect(preset)
                } label: {
                    HStack(spacing: 8) {
                        Text(L10n.presetTitle(preset))
                            .font(.headline)
                        Spacer(minLength: 4)
                        if selection == preset {
                            Image(systemName: "checkmark")
                                .foregroundStyle(Color.accentColor)
                                .accessibilityHidden(true)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(selection == preset ? .isSelected : [])
                }
            }
        }
        .buttonStyle(.borderless)
        .navigationTitle(L10n.temperature)
    }
}
