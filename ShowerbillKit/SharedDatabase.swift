import Foundation
import SwiftData

@MainActor
public final class SharedDatabase {
    public static let shared = SharedDatabase()

    public let container: ModelContainer
    public let controller: ShowerController
    public let usingMemoryStore: Bool

    private init() {
        do {
            let container = try Self.makeContainer(inMemory: false)
            self.container = container
            usingMemoryStore = false
            controller = ShowerController(container: container, usingMemoryStore: false)
        } catch {
            let container = (try? Self.makeContainer(inMemory: true)) ?? Self.fallbackContainer()
            self.container = container
            usingMemoryStore = true
            controller = ShowerController(container: container, usingMemoryStore: true)
        }
    }

    public static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        let schema = Schema([ShowerRecord.self, SettingsRecord.self])
        let configuration: ModelConfiguration
        if inMemory {
            configuration = ModelConfiguration(
                "ShowerbillMemory",
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )
        } else {
            let url = AppGroup.storeURL()
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            configuration = ModelConfiguration(
                "Showerbill",
                schema: schema,
                url: url,
                cloudKitDatabase: .none
            )
        }
        return try ModelContainer(for: schema, configurations: configuration)
    }

    private static func fallbackContainer() -> ModelContainer {
        let schema = Schema([ShowerRecord.self, SettingsRecord.self])
        let configuration = ModelConfiguration(
            "ShowerbillFallback",
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        guard let container = try? ModelContainer(for: schema, configurations: configuration) else {
            fatalError("SwiftData não abriu nem em memória.")
        }
        return container
    }
}
