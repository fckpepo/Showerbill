import SwiftData
import SwiftUI
import BanhoKit

@main
struct BanhoApp: App {
    @State private var controller: ShowerController
    @State private var entitlements: EntitlementStore

    init() {
        let database = SharedDatabase.shared
        let controller = database.controller
        let entitlements = EntitlementStore()
        entitlements.forceUnlocked = LaunchFlags.unlocked
        PhoneSync.shared.attach(controller)
        if LaunchFlags.demoData {
            controller.seedDemoIfEmpty()
        }
        _controller = State(initialValue: controller)
        _entitlements = State(initialValue: entitlements)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(controller)
                .environment(entitlements)
                .environment(\.locale, BanhoFormat.locale)
                .task {
                    await entitlements.start()
                }
        }
        .modelContainer(SharedDatabase.shared.container)
    }
}
