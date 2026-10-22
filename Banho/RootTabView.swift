import SwiftUI
import BanhoKit

struct RootTabView: View {
    @State private var tab: Int = {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-tab"), i + 1 < a.count, let n = Int(a[i + 1]) { return n }
        #endif
        return 0
    }()
    @Environment(EntitlementStore.self) private var entitlements
    @Environment(ShowerController.self) private var controller
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView(selection: $tab) {
            Tab(L10n.appName, systemImage: "drop.fill", value: 0) {
                NavigationStack {
                    ShowerTimerView()
                }
            }
            Tab(L10n.stats, systemImage: "chart.bar.fill", value: 1) {
                NavigationStack {
                    GatedScreen(intro: L10n.statsPitch) {
                        StatsView()
                    }
                }
            }
            Tab(L10n.achievements, systemImage: "trophy.fill", value: 2) {
                NavigationStack {
                    GatedScreen(intro: L10n.achievementsPitch) {
                        AchievementsView()
                    }
                }
            }
            Tab(L10n.settings, systemImage: "gearshape.fill", value: 3) {
                NavigationStack {
                    SettingsView()
                }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                PhoneSync.shared.push()
            }
            if phase == .background {
                controller.persistSettings()
            }
        }
    }
}

struct GatedScreen<Content: View>: View {
    @Environment(EntitlementStore.self) private var entitlements
    var intro: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        if !entitlements.didCheck && !entitlements.forceUnlocked {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .navigationTitle(L10n.paywallTitle)
        } else if entitlements.hasAccess {
            content()
        } else {
            PaywallView(intro: intro)
        }
    }
}
