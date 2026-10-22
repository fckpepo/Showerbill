import Foundation

public enum SyncOrigin: String, Codable, Sendable {
    case iphone
    case watch
}

public struct ShowerPayload: Equatable, Sendable, Codable {
    public var id: UUID
    public var startedAt: Date
    public var endedAt: Date?
    public var inputs: CostInputs
    public var presetRaw: String
    public var energyCost: Double
    public var waterCost: Double

    public init(
        id: UUID,
        startedAt: Date,
        endedAt: Date?,
        inputs: CostInputs,
        presetRaw: String,
        energyCost: Double,
        waterCost: Double
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.inputs = inputs
        self.presetRaw = presetRaw
        self.energyCost = energyCost
        self.waterCost = waterCost
    }
}

public struct SyncSnapshot: Equatable, Sendable, Codable {
    public var origin: SyncOrigin
    public var sentAt: Date
    /// O iPhone é a fonte dos ajustes. O relógio só liga isto depois de receber o iPhone ou de mudar o preset local.
    public var settingsAreAuthoritative: Bool
    public var settings: SettingsSnapshot
    public var showers: [ShowerPayload]

    public init(
        origin: SyncOrigin,
        sentAt: Date,
        settingsAreAuthoritative: Bool,
        settings: SettingsSnapshot,
        showers: [ShowerPayload]
    ) {
        self.origin = origin
        self.sentAt = sentAt
        self.settingsAreAuthoritative = settingsAreAuthoritative
        self.settings = settings
        self.showers = showers
    }
}

public struct ApplyResult: Equatable, Sendable {
    public var didChange: Bool
    public var shouldPushBack: Bool

    public init(didChange: Bool, shouldPushBack: Bool) {
        self.didChange = didChange
        self.shouldPushBack = shouldPushBack
    }
}

public enum SyncCoding {
    public static let payloadKey = "payload"

    public static func encode(_ snapshot: SyncSnapshot) -> Data? {
        try? encoder.encode(snapshot)
    }

    public static func decode(_ data: Data) -> SyncSnapshot? {
        try? decoder.decode(SyncSnapshot.self, from: data)
    }

    public static func data(from message: [String: Any]) -> Data? {
        message[payloadKey] as? Data
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        return decoder
    }()
}
