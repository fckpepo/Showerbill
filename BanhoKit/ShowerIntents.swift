import AppIntents
import Foundation

public struct StartShowerIntent: AppIntent {
    public static var title: LocalizedStringResource = LocalizedStringResource(
        "timer.start",
        defaultValue: "Iniciar banho"
    )
    public static var description = IntentDescription(
        LocalizedStringResource(
            "intent.start.detail",
            defaultValue: "Começa a contar o tempo do banho."
        )
    )
    public static var openAppWhenRun = true

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let controller = SharedDatabase.shared.controller
        if controller.active != nil {
            return .result(dialog: IntentDialog(L10n.alreadyRunningDialog))
        }
        controller.start()
        return .result(dialog: IntentDialog(L10n.startedDialogResource))
    }
}

public struct StopShowerIntent: AppIntent {
    public static var title: LocalizedStringResource = LocalizedStringResource(
        "intent.stopTitle",
        defaultValue: "Parar banho"
    )
    public static var description = IntentDescription(
        LocalizedStringResource(
            "intent.stop.detail",
            defaultValue: "Encerra o banho em andamento."
        )
    )
    public static var openAppWhenRun = true

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let controller = SharedDatabase.shared.controller
        guard controller.active != nil else {
            return .result(dialog: IntentDialog(L10n.nothingRunningDialog))
        }
        controller.stop()
        return .result(dialog: IntentDialog(L10n.stoppedDialogResource))
    }
}
