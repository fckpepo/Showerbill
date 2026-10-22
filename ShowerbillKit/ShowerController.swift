import Foundation
import Observation
import SwiftData

@MainActor
@Observable
public final class ShowerController {
    public private(set) var showers: [ShowerRecord] = []
    public var settings: SettingsRecord
    public var usingMemoryStore: Bool
    public var onChange: ((Bool) -> Void)?

    @ObservationIgnored private let context: ModelContext
    /// Keeps the store alive for callers that do not retain the container themselves.
    @ObservationIgnored private let container: ModelContainer

    public init(container: ModelContainer, usingMemoryStore: Bool = false) {
        self.container = container
        self.context = container.mainContext
        self.usingMemoryStore = usingMemoryStore
        if let existing = try? context.fetch(FetchDescriptor<SettingsRecord>()).first {
            settings = existing
        } else {
            let created = SettingsRecord()
            context.insert(created)
            try? context.save()
            settings = created
        }
        reload()
        refreshSnapshot()
    }

    public var active: ShowerRecord? {
        showers.first { $0.endedAt == nil }
    }

    public func summaries(now: Date = .now) -> [ShowerSummary] {
        showers.map { $0.summary(now: now) }
    }

    @discardableResult
    public func start(at date: Date = .now) -> ShowerRecord {
        if let active {
            return active
        }
        let inputs = settings.snapshot().costInputs()
        let record = ShowerRecord(
            startedAt: date,
            inputs: inputs,
            presetRaw: settings.presetRaw
        )
        context.insert(record)
        commit(push: true)
        return record
    }

    @discardableResult
    public func stop(at date: Date = .now) -> ShowerRecord? {
        guard let active else { return nil }
        finish(active, at: max(date, active.startedAt))
        commit(push: true)
        return active
    }

    public func persistSettings() {
        settings.apply(settings.snapshot())
        commit(push: true)
    }

    /// Saves the heating preset and marks this watch as allowed to publish it.
    /// The phone keeps every other setting and applies only the preset.
    public func selectPreset(_ preset: ElectricPreset) {
        watchCanSendSettings = true
        settings.preset = preset
        persistSettings()
    }

    public func seedDemoIfEmpty(now: Date = .now, calendar: Calendar = .current) {
        guard showers.isEmpty else { return }
        var demo = SettingsSnapshot.standard
        demo.includeWater = true
        demo.billingResetDay = 1
        demo.preset = .morno
        settings.apply(demo)
        let inputs = settings.snapshot()
        let samples: [(Int, Double, ElectricPreset)] = [
            (-40, 10, .morno),
            (-35, 12, .inverno),
            (-30, 8, .verao),
            (-25, 9, .morno),
            (-20, 8, .verao),
            (-16, 11, .morno),
            (-12, 6, .inverno),
            (-8, 5, .verao),
            (-6, 22, .inverno),
            (-5, 8, .morno),
            (-4, 7, .verao),
            (-3, 9, .morno),
            (-2, 4, .verao),
            (-1, 8, .inverno)
        ]
        for sample in samples {
            guard let day = calendar.date(byAdding: .day, value: sample.0, to: now) else { continue }
            let start = date(on: day, hour: 7, minute: 10, calendar: calendar)
            let end = start.addingTimeInterval(sample.1 * 60)
            insert(
                start: start,
                end: end,
                inputs: inputs.costInputs(for: sample.2),
                preset: sample.2
            )
        }
        let activeStart = now.addingTimeInterval(-6 * 60)
        insert(
            start: activeStart,
            end: nil,
            inputs: inputs.costInputs(for: .morno),
            preset: .morno
        )
        commit(push: true)
    }

    public var watchCanSendSettings = false

    public func snapshot(origin: SyncOrigin, now: Date = .now) -> SyncSnapshot {
        let payloads = showers
            .map { $0.payload() }
            .sorted { lhs, rhs in
                if lhs.startedAt == rhs.startedAt {
                    return lhs.id.uuidString < rhs.id.uuidString
                }
                return lhs.startedAt < rhs.startedAt
            }
        let authoritative = origin == .iphone || watchCanSendSettings
        return SyncSnapshot(
            origin: origin,
            sentAt: now,
            settingsAreAuthoritative: authoritative,
            settings: settings.snapshot(),
            showers: payloads
        )
    }

    @discardableResult
    public func apply(snapshot: SyncSnapshot, now: Date = .now) -> ApplyResult {
        var didChange = false
        var shouldPushBack = false
        let localSettings = settings.snapshot()
        if snapshot.origin == .iphone {
            watchCanSendSettings = true
            if localSettings != snapshot.settings.clamped() {
                settings.apply(snapshot.settings)
                didChange = true
            }
        } else if snapshot.settingsAreAuthoritative, localSettings.preset != snapshot.settings.preset {
            var updated = localSettings
            updated.preset = snapshot.settings.preset
            settings.apply(updated)
            didChange = true
        }

        for payload in snapshot.showers {
            let outcome = upsert(payload, now: now)
            didChange = didChange || outcome.changed
            shouldPushBack = shouldPushBack || outcome.rejectedActive
        }
        if didChange || shouldPushBack {
            commit(push: shouldPushBack)
        }
        return ApplyResult(didChange: didChange, shouldPushBack: shouldPushBack)
    }

    public func refreshSnapshot(now: Date = .now) {
        let summaries = self.summaries(now: now)
        let cycle = BillingCycle.containing(
            now,
            resetDay: settings.billingResetDay,
            calendar: .current
        )
        let stats = StatsEngine.stats(showers: summaries, cycle: cycle)
        let snapshot = WidgetSnapshot(
            activeStartedAt: active?.startedAt,
            activePresetRaw: active?.presetRaw,
            cycleSeconds: stats.totalDuration,
            cycleCost: stats.totalCost,
            cycleCount: stats.showerCount,
            updatedAt: now,
            currency: settings.currency
        )
        snapshot.save()
    }

    private func upsert(_ payload: ShowerPayload, now: Date) -> (changed: Bool, rejectedActive: Bool) {
        if let existing = showers.first(where: { $0.id == payload.id }) {
            return (merge(existing, with: payload), false)
        }
        if payload.endedAt == nil, let active, active.id != payload.id {
            if payload.startedAt < active.startedAt {
                finish(active, at: max(active.startedAt, now))
                insert(payload)
                reload()
                return (true, false)
            }
            return (false, true)
        }
        insert(payload)
        reload()
        return (true, false)
    }

    private func merge(_ existing: ShowerRecord, with payload: ShowerPayload) -> Bool {
        if existing.endedAt == nil, let remoteEnd = payload.endedAt {
            existing.apply(payload)
            existing.endedAt = max(remoteEnd, existing.startedAt)
            return true
        }
        if existing.endedAt != nil, payload.endedAt == nil {
            return false
        }
        if existing.endedAt == nil, payload.endedAt == nil, payload.startedAt < existing.startedAt {
            existing.startedAt = payload.startedAt
            return true
        }
        return false
    }

    private func insert(_ payload: ShowerPayload) {
        let record = ShowerRecord(
            id: payload.id,
            startedAt: payload.startedAt,
            endedAt: payload.endedAt,
            inputs: payload.inputs,
            presetRaw: payload.presetRaw,
            energyCost: payload.energyCost,
            waterCost: payload.waterCost
        )
        if payload.endedAt != nil {
            let estimate = CostCalculator.estimate(
                inputs: payload.inputs,
                duration: max(0, (payload.endedAt ?? payload.startedAt).timeIntervalSince(payload.startedAt))
            )
            if payload.energyCost == 0, payload.waterCost == 0, estimate.total > 0 {
                record.energyCost = estimate.energy
                record.waterCost = estimate.water
            }
        }
        context.insert(record)
    }

    private func insert(start: Date, end: Date?, inputs: CostInputs, preset: ElectricPreset) {
        let duration = end.map { max(0, $0.timeIntervalSince(start)) } ?? 0
        let estimate = CostCalculator.estimate(inputs: inputs, duration: duration)
        let record = ShowerRecord(
            startedAt: start,
            endedAt: end,
            inputs: inputs,
            presetRaw: preset.rawValue,
            energyCost: end == nil ? 0 : estimate.energy,
            waterCost: end == nil ? 0 : estimate.water
        )
        context.insert(record)
    }

    private func finish(_ record: ShowerRecord, at date: Date) {
        let end = max(date, record.startedAt)
        record.endedAt = end
        let estimate = CostCalculator.estimate(
            inputs: record.costInputs,
            duration: end.timeIntervalSince(record.startedAt)
        )
        record.energyCost = estimate.energy
        record.waterCost = estimate.water
    }

    private func commit(push: Bool) {
        try? context.save()
        reload()
        refreshSnapshot()
        onChange?(push)
    }

    private func reload() {
        let descriptor = FetchDescriptor<ShowerRecord>(
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        showers = (try? context.fetch(descriptor)) ?? []
    }

    private func date(on day: Date, hour: Int, minute: Int, calendar: Calendar) -> Date {
        var parts = calendar.dateComponents([.year, .month, .day], from: day)
        parts.hour = hour
        parts.minute = minute
        parts.second = 0
        return calendar.date(from: parts) ?? day
    }
}
