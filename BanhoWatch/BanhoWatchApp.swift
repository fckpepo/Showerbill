import SwiftData
import SwiftUI
import BanhoKit

@main
struct BanhoWatchApp: App {
    @State private var controller: ShowerController
    @State private var entitlements: EntitlementStore

    init() {
        let database = SharedDatabase.shared
        let controller = database.controller
        let entitlements = EntitlementStore()
        entitlements.forceUnlocked = LaunchFlags.unlocked
        WatchSync.shared.attach(controller)
        if LaunchFlags.demoData {
            controller.seedDemoIfEmpty()
        }
        _controller = State(initialValue: controller)
        _entitlements = State(initialValue: entitlements)
    }

    var body: some Scene {
        WindowGroup {
            WatchRootView()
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
