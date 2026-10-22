import AppIntents
import ShowerbillKit

struct ShowerbillShortcuts: AppShortcutsProvider {
    static var shortcutTileColor: ShortcutTileColor = .blue

    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartShowerIntent(),
            phrases: [
                "Iniciar banho no \(.applicationName)",
                "Começar o banho no \(.applicationName)",
                "Ligar o banho no \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource("timer.start", defaultValue: "Iniciar banho"),
            systemImageName: "drop.fill"
        )
        AppShortcut(
            intent: StopShowerIntent(),
            phrases: [
                "Parar banho no \(.applicationName)",
                "Encerrar o banho no \(.applicationName)",
                "Terminar o banho no \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource("intent.stopTitle", defaultValue: "Parar banho"),
            systemImageName: "stop.fill"
        )
    }
}
