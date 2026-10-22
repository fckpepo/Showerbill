import Foundation

public struct WidgetSnapshot: Codable, Equatable, Sendable {
    public var activeStartedAt: Date?
    public var activePresetRaw: String?
    public var cycleSeconds: TimeInterval
    public var cycleCost: Double
    public var cycleCount: Int
    public var updatedAt: Date
    public var currency: AppCurrency

    public static let storageKey = "widget.snapshot.v1"

    public init(
        activeStartedAt: Date?,
        activePresetRaw: String?,
        cycleSeconds: TimeInterval,
        cycleCost: Double,
        cycleCount: Int,
        updatedAt: Date,
        currency: AppCurrency = .brl
    ) {
        self.activeStartedAt = activeStartedAt
        self.activePresetRaw = activePresetRaw
        self.cycleSeconds = cycleSeconds
        self.cycleCost = cycleCost
        self.cycleCount = cycleCount
        self.updatedAt = updatedAt
        self.currency = currency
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

extension WidgetSnapshot {
    private enum CodingKeys: String, CodingKey {
        case activeStartedAt, activePresetRaw, cycleSeconds, cycleCost, cycleCount, updatedAt, currency
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        activeStartedAt = try container.decodeIfPresent(Date.self, forKey: .activeStartedAt)
        activePresetRaw = try container.decodeIfPresent(String.self, forKey: .activePresetRaw)
        cycleSeconds = try container.decode(TimeInterval.self, forKey: .cycleSeconds)
        cycleCost = try container.decode(Double.self, forKey: .cycleCost)
        cycleCount = try container.decode(Int.self, forKey: .cycleCount)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
        if let raw = try container.decodeIfPresent(String.self, forKey: .currency),
           let parsed = AppCurrency(rawValue: raw) {
            currency = parsed
        } else {
            currency = .brl
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(activeStartedAt, forKey: .activeStartedAt)
        try container.encodeIfPresent(activePresetRaw, forKey: .activePresetRaw)
        try container.encode(cycleSeconds, forKey: .cycleSeconds)
        try container.encode(cycleCost, forKey: .cycleCost)
        try container.encode(cycleCount, forKey: .cycleCount)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(currency.rawValue, forKey: .currency)
    }
}
