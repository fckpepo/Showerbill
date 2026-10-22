import AppIntents
import Foundation

public struct StartShowerIntent: AppIntent {
    public static var title: LocalizedStringResource = "Iniciar banho"
    public static var description = IntentDescription("Começa a contar o tempo do banho.")
    public static var openAppWhenRun = true

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let controller = SharedDatabase.shared.controller
        if controller.active != nil {
            return .result(dialog: "O banho já está em andamento.")
        }
        controller.start()
        return .result(dialog: "Banho iniciado.")
    }
}

public struct StopShowerIntent: AppIntent {
    public static var title: LocalizedStringResource = "Parar banho"
    public static var description = IntentDescription("Encerra o banho em andamento.")
    public static var openAppWhenRun = true

    public init() {}

    @MainActor
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let controller = SharedDatabase.shared.controller
        guard controller.active != nil else {
            return .result(dialog: "Nenhum banho em andamento.")
        }
        controller.stop()
        return .result(dialog: "Banho encerrado.")
    }
}
