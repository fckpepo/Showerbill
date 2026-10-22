import Foundation

public struct WidgetSnapshot: Codable, Equatable, Sendable {
    public var activeStartedAt: Date?
    public var activePresetRaw: String?
    public var cycleSeconds: TimeInterval
    public var cycleCost: Double
    public var cycleCount: Int
    public var updatedAt: Date

    public static let storageKey = "widget.snapshot.v1"

    public init(
        activeStartedAt: Date?,
        activePresetRaw: String?,
        cycleSeconds: TimeInterval,
        cycleCost: Double,
        cycleCount: Int,
        updatedAt: Date
    ) {
        self.activeStartedAt = activeStartedAt
        self.activePresetRaw = activePresetRaw
        self.cycleSeconds = cycleSeconds
        self.cycleCost = cycleCost
        self.cycleCount = cycleCount
        self.updatedAt = updatedAt
    }

    public static var empty: WidgetSnapshot {
        WidgetSnapshot(
            activeStartedAt: nil,
            activePresetRaw: nil,
            cycleSeconds: 0,
            cycleCost: 0,
            cycleCount: 0,
            updatedAt: .now
        )
    }

    public static func load(defaults: UserDefaults = AppGroup.defaults()) -> WidgetSnapshot {
        guard let data = defaults.data(forKey: storageKey),
              let snapshot = try? JSONDecoder().decode(WidgetSnapshot.self, from: data) else {
            return .empty
        }
        return snapshot
    }

    public func save(defaults: UserDefaults = AppGroup.defaults()) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}
