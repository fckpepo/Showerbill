import XCTest
@testable import ShowerbillKit

@MainActor
final class SyncMergeTests: XCTestCase {
    func testRemoteStopEndsTheLocalShower() throws {
        let controller = try makeController()
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let record = controller.start(at: start)
        let end = start.addingTimeInterval(600)
        var payload = record.payload()
        payload.endedAt = end
        let estimate = CostCalculator.estimate(inputs: payload.inputs, duration: 600)
        payload.energyCost = estimate.energy
        payload.waterCost = estimate.water

        let result = controller.apply(snapshot: snapshot(showers: [payload], settings: controller.settings.snapshot()))
        XCTAssertTrue(result.didChange)
        XCTAssertNil(controller.active)
        XCTAssertEqual(controller.showers.first { $0.id == record.id }?.endedAt, end)
        XCTAssertEqual(controller.showers.first { $0.id == record.id }?.energyCost ?? -1, estimate.energy, accuracy: 0.000_001)
    }

    func testLaterRemoteStartIsRejected() throws {
        let controller = try makeController()
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let local = controller.start(at: start)
        let remote = ShowerPayload(
            id: UUID(),
            startedAt: start.addingTimeInterval(30),
            endedAt: nil,
            inputs: local.costInputs,
            presetRaw: local.presetRaw,
            energyCost: 0,
            waterCost: 0
        )
        let result = controller.apply(snapshot: snapshot(showers: [remote], settings: controller.settings.snapshot()))
        XCTAssertTrue(result.shouldPushBack)
        XCTAssertEqual(controller.active?.id, local.id)
        XCTAssertNil(controller.showers.first { $0.id == remote.id })
    }

    func testEarlierRemoteStartBecomesActive() throws {
        let controller = try makeController()
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let local = controller.start(at: start.addingTimeInterval(120))
        let remote = ShowerPayload(
            id: UUID(),
            startedAt: start,
            endedAt: nil,
            inputs: local.costInputs,
            presetRaw: ElectricPreset.inverno.rawValue,
            energyCost: 0,
            waterCost: 0
        )
        _ = controller.apply(snapshot: snapshot(showers: [remote], settings: controller.settings.snapshot()))
        XCTAssertEqual(controller.active?.id, remote.id)
        XCTAssertNotNil(controller.showers.first { $0.id == local.id }?.endedAt)
    }

    func testWatchPresetDoesNotOverwritePhoneSettingsBeforeItIsAuthoritative() throws {
        let controller = try makeController()
        controller.settings.preset = .inverno
        controller.settings.pricePerKWh = 1.25
        var remoteSettings = controller.settings.snapshot()
        remoteSettings.preset = .verao
        remoteSettings.pricePerKWh = 0.1
        let snapshot = SyncSnapshot(
            origin: .watch,
            sentAt: .now,
            settingsAreAuthoritative: false,
            settings: remoteSettings,
            showers: []
        )
        _ = controller.apply(snapshot: snapshot)
        XCTAssertEqual(controller.settings.preset, .inverno)
        XCTAssertEqual(controller.settings.pricePerKWh, 1.25, accuracy: 0.000_001)
    }

    func testPhoneSettingsReplaceWatchSettings() throws {
        let controller = try makeController()
        var remote = SettingsSnapshot.standard
        remote.preset = .verao
        remote.pricePerKWh = 1.4
        remote.billingResetDay = 12
        let snapshot = SyncSnapshot(
            origin: .iphone,
            sentAt: .now,
            settingsAreAuthoritative: true,
            settings: remote,
            showers: []
        )
        _ = controller.apply(snapshot: snapshot)
        XCTAssertEqual(controller.settings.preset, .verao)
        XCTAssertEqual(controller.settings.pricePerKWh, 1.4, accuracy: 0.000_001)
        XCTAssertEqual(controller.settings.billingResetDay, 12)
        XCTAssertTrue(controller.watchCanSendSettings)
    }

    private func makeController() throws -> ShowerController {
        let container = try SharedDatabase.makeContainer(inMemory: true)
        return ShowerController(container: container, usingMemoryStore: true)
    }

    private func snapshot(showers: [ShowerPayload], settings: SettingsSnapshot) -> SyncSnapshot {
        SyncSnapshot(
            origin: .watch,
            sentAt: Date(timeIntervalSince1970: 1_700_000_500),
            settingsAreAuthoritative: true,
            settings: settings,
            showers: showers
        )
    }
}
