import SwiftUI
import BanhoKit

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
                .banhoGlassButton()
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

        return ScrollView {
            VStack(spacing: 8) {
                if let active {
                    Text(BanhoFormat.clock(elapsed))
                        .font(.system(size: 36, weight: .medium, design: .monospaced))
                        .monospacedDigit()
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                        .accessibilityLabel(L10n.time)
                        .accessibilityValue(BanhoFormat.spoken(elapsed))
                    if let average = ShowerPace.averageDuration(of: summaries),
                       let progress = ShowerPace.progress(elapsed: elapsed, average: average) {
                        Capsule()
                            .fill(Color.primary.opacity(0.15))
                            .frame(height: 4)
                            .overlay(alignment: .leading) {
                                GeometryReader { proxy in
                                    Capsule()
                                        .fill(Color.accentColor)
                                        .frame(width: proxy.size.width * CGFloat(progress))
                                }
                            }
                            .clipShape(Capsule())
                            .accessibilityLabel(L10n.averageCaption(BanhoFormat.shortMinutes(average)))
                    }
                    Text(BanhoFormat.currency(liveCost, currency: controller.settings.currency))
                        .font(.headline)
                        .monospacedDigit()
                    Text(L10n.estimate)
                        .font(.caption2)
                    Text(L10n.presetTitle(active.preset))
                        .font(.caption2)
                } else {
                    Image(systemName: "drop.fill")
                        .font(.title3)
                        .foregroundStyle(Color.accentColor)
                    Text(L10n.idleTitle)
                        .font(.headline)
                        .multilineTextAlignment(.center)
                }

                Text("\(L10n.thisCycle) \(BanhoFormat.clock(stats.totalDuration))")
                    .font(.caption2)
                    .monospacedDigit()

                if controller.settings.heat == .electric, active == nil {
                    let preset = controller.settings.preset
                    Button {
                        showPresets = true
                    } label: {
                        Text(L10n.presetTitle(preset))
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 4)
                    }
                    .banhoGlassButton()
                    .accessibilityLabel(L10n.presetTitle(preset))
                    .accessibilityHint(L10n.chooseTemperature)
                    .accessibilityIdentifier("watch.preset")
                }

                Button {
                    if active == nil {
                        controller.start()
                    } else {
                        controller.stop()
                    }
                } label: {
                    Label(
                        active == nil ? L10n.startShower : L10n.stopShower,
                        systemImage: active == nil ? "play.fill" : "stop.fill"
                    )
                }
                .banhoGlassButton(prominent: true)
                .tint(active == nil ? Color.accentColor : Color.red)

                Text(L10n.settingsOnIPhone)
                    .font(.caption2)
            }
            .padding(.horizontal, 4)
        }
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
