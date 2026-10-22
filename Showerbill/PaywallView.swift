import SwiftUI
import ShowerbillKit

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

                lifetimeCard

                ShowerbillGlassGroup(spacing: 8) {
                    VStack(spacing: 16) {
                        Button {
                            Task { await entitlements.purchase() }
                        } label: {
                            Text(L10n.unlock)
                                .frame(maxWidth: .infinity)
                        }
                        .showerbillGlassButton(prominent: true)
                        .controlSize(.extraLarge)

                        Button {
                            Task { await entitlements.restore() }
                        } label: {
                            Text(L10n.restore)
                                .frame(maxWidth: .infinity)
                        }
                        .showerbillGlassButton()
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
        .showerbillScrollToolbar()
    }

    private var lifetimeCard: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(L10n.lifetimeTitle)
                    .font(.headline)
                Text(L10n.lifetimeDetail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if let price = entitlements.product?.displayPrice {
                Text(price)
                    .font(.headline)
                    .monospacedDigit()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .center) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.accentColor.opacity(0.12))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.accentColor, lineWidth: 1.5)
        }
        .accessibilityElement(children: .combine)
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
