import SwiftUI
import BanhoKit

struct PaywallView: View {
    @Environment(EntitlementStore.self) private var entitlements
    var intro: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(Color.accentColor)
                        .accessibilityHidden(true)
                    Text(L10n.paywallTitle)
                        .font(.largeTitle.bold())
                    Text(intro)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 16) {
                    benefit("chart.bar.fill", L10n.statsPitch)
                    benefit("trophy.fill", L10n.achievementsPitch)
                    benefit("applewatch", L10n.watchPitch)
                }

                if let product = entitlements.product {
                    Text(product.displayPrice)
                        .font(.title2.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }

                GlassEffectContainer(spacing: 8) {
                    VStack(spacing: 16) {
                        Button {
                            Task { await entitlements.purchase() }
                        } label: {
                            Text(L10n.unlock)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glassProminent)
                        .controlSize(.large)

                        Button {
                            Task { await entitlements.restore() }
                        } label: {
                            Text(L10n.restore)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.large)
                    }
                }
                .disabled(entitlements.isBusy)

                if entitlements.isBusy {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }

                if let error = entitlements.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Text(L10n.oneTime)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
            .padding(24)
        }
        .navigationTitle(L10n.paywallTitle)
        .toolbarMinimizationBehavior(.onScrollDown, for: .navigationBar)
    }

    private func benefit(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: symbol)
                .frame(width: 24)
                .foregroundStyle(Color.accentColor)
            Text(text)
                .font(.body)
        }
    }
}
