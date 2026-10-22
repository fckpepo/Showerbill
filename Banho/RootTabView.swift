import SwiftUI
import BanhoKit

struct RootTabView: View {
    @Environment(EntitlementStore.self) private var entitlements
    @Environment(ShowerController.self) private var controller
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            Tab(L10n.appName, systemImage: "drop.fill") {
                NavigationStack {
                    ShowerTimerView()
                }
            }
            Tab(L10n.stats, systemImage: "chart.bar.fill") {
                NavigationStack {
                    GatedScreen(intro: L10n.statsPitch) {
                        StatsView()
                    }
                }
            }
            Tab(L10n.achievements, systemImage: "trophy.fill") {
                NavigationStack {
                    GatedScreen(intro: L10n.achievementsPitch) {
                        AchievementsView()
                    }
                }
            }
            Tab(L10n.settings, systemImage: "gearshape.fill") {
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
