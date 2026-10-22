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
                .buttonStyle(.glass)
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
                WatchPresetList(
                    watts: { controller.settings.snapshot().watts(for: $0) },
                    selection: presetBinding
                )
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
                    Text(BanhoFormat.currency(liveCost))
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
                    let watts = controller.settings.snapshot().watts(for: preset)
                    Button {
                        showPresets = true
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(L10n.presetTitle(preset))
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text(BanhoFormat.watts(watts))
                                .font(.body)
                                .monospacedDigit()
                                .foregroundStyle(.primary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 4)
                    }
                    .buttonStyle(.glass)
                    .accessibilityLabel(L10n.presetTitle(preset))
                    .accessibilityValue(BanhoFormat.watts(watts))
                    .accessibilityHint(L10n.choosePower)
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
                .buttonStyle(.glassProminent)
                .tint(active == nil ? Color.accentColor : Color.red)

                Text(L10n.settingsOnIPhone)
                    .font(.caption2)
            }
            .padding(.horizontal, 4)
        }
    }

    private var presetBinding: Binding<ElectricPreset> {
        Binding(
            get: { controller.settings.preset },
            set: { newValue in
                controller.settings.preset = newValue
                controller.persistSettings()
            }
        )
    }
}

private struct WatchPresetList: View {
    var watts: (ElectricPreset) -> Double
    @Binding var selection: ElectricPreset
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List(ElectricPreset.allCases) { preset in
            Button {
                selection = preset
                dismiss()
            } label: {
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.presetTitle(preset))
                            .font(.headline)
                        Text(BanhoFormat.watts(watts(preset)))
                            .font(.body)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 4)
                    if selection == preset {
                        Image(systemName: "checkmark")
                            .foregroundStyle(Color.accentColor)
                            .accessibilityHidden(true)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selection == preset ? .isSelected : [])
        }
        .navigationTitle(L10n.power)
    }
}
