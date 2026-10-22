import SwiftUI
import BanhoKit

struct SettingsView: View {
    @Environment(ShowerController.self) private var controller
    @Environment(EntitlementStore.self) private var entitlements
    @Environment(\.scenePhase) private var scenePhase
    @FocusState private var field: Field?

    private enum Field: Hashable {
        case summer, warm, winter, kWh, bottlePrice, bottleKg, kgPerHour, gasPrice, gasRate, flow, waterPrice
    }

    var body: some View {
        @Bindable var settings = controller.settings
        Form {
            Section {
                Stepper(value: $settings.billingResetDay, in: 1...31) {
                    Text("\(L10n.billingDay): \(settings.billingResetDay)")
                }
                .onChange(of: settings.billingResetDay) { _, _ in
                    controller.persistSettings()
                }
            } header: {
                Text(L10n.billingSection)
            } footer: {
                Text(L10n.billingFooter)
            }

            Section {
                Picker(L10n.heatSection, selection: Binding(
                    get: { settings.heat },
                    set: { settings.heat = $0 }
                )) {
                    Text(L10n.electric).tag(HeatKind.electric)
                    Text(L10n.glp).tag(HeatKind.glp)
                    Text(L10n.piped).tag(HeatKind.piped)
                }
                .onChange(of: settings.heat) { _, _ in
                    controller.persistSettings()
                }
            } header: {
                Text(L10n.heatSection)
            }

            if settings.heat == .electric {
                Section {
                    numberField(L10n.wattsSummer, value: $settings.wattsVerao, field: .summer, fraction: 0)
                    numberField(L10n.wattsWarm, value: $settings.wattsMorno, field: .warm, fraction: 0)
                    numberField(L10n.wattsWinter, value: $settings.wattsInverno, field: .winter, fraction: 0)
                    numberField(L10n.priceKWh, value: $settings.pricePerKWh, field: .kWh, fraction: 4)
                    Picker(L10n.warm, selection: Binding(
                        get: { settings.preset },
                        set: { settings.preset = $0 }
                    )) {
                        Text(L10n.summer).tag(ElectricPreset.verao)
                        Text(L10n.warm).tag(ElectricPreset.morno)
                        Text(L10n.winter).tag(ElectricPreset.inverno)
                    }
                    .onChange(of: settings.preset) { _, _ in
                        controller.persistSettings()
                    }
                }
            }

            if settings.heat == .glp {
                Section {
                    numberField(L10n.bottlePrice, value: $settings.bottlePrice, field: .bottlePrice, fraction: 2)
                    numberField(L10n.bottleKg, value: $settings.bottleKilograms, field: .bottleKg, fraction: 2)
                    numberField(L10n.kgPerHour, value: $settings.kilogramsPerHour, field: .kgPerHour, fraction: 3)
                    LabeledContent(L10n.pricePerKg) {
                        Text(BanhoFormat.currency(settings.snapshot().pricePerKilogram))
                            .monospacedDigit()
                    }
                } header: {
                    Text(L10n.bottleSection)
                }
            }

            if settings.heat == .piped {
                Section {
                    numberField(L10n.gasPrice, value: $settings.gasPricePerCubicMeter, field: .gasPrice, fraction: 3)
                    numberField(L10n.gasRate, value: $settings.cubicMetersPerHour, field: .gasRate, fraction: 3)
                } header: {
                    Text(L10n.pipedSection)
                }
            }

            Section {
                Toggle(L10n.includeWater, isOn: $settings.includeWater)
                    .onChange(of: settings.includeWater) { _, _ in
                        controller.persistSettings()
                    }
                if settings.includeWater {
                    numberField(L10n.flow, value: $settings.litersPerMinute, field: .flow, fraction: 2)
                    numberField(L10n.waterPrice, value: $settings.waterPricePerCubicMeter, field: .waterPrice, fraction: 3)
                }
            } header: {
                Text(L10n.waterSection)
            } footer: {
                Text(L10n.estimateFooter)
            }

            Section {
                LabeledContent(L10n.unlockSection) {
                    Text(entitlements.hasAccess ? L10n.entitlementOn : L10n.entitlementOff)
                }
                if !entitlements.hasAccess {
                    Button(L10n.unlock) {
                        Task { await entitlements.purchase() }
                    }
                }
                Button(L10n.restore) {
                    Task { await entitlements.restore() }
                }
                if let error = entitlements.errorMessage {
                    Text(error)
                        .font(.footnote)
                }
            } header: {
                Text(L10n.unlockSection)
            }

            Section {
                Text(L10n.siriHint)
            } header: {
                Text(L10n.siriSection)
            }

            Section {
                LabeledContent(L10n.version, value: appVersion)
            } header: {
                Text(L10n.about)
            }
        }
        .navigationTitle(L10n.settings)
        .toolbarMinimizationBehavior(.onScrollDown, for: .navigationBar)
        .toolbar {
            ToolbarSpacer(.flexible, placement: .keyboard)
            ToolbarItem(placement: .keyboard) {
                Button(L10n.ok) {
                    field = nil
                    controller.persistSettings()
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                controller.persistSettings()
            }
        }
        .onDisappear {
            controller.persistSettings()
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private func numberField(
        _ title: String,
        value: Binding<Double>,
        field: Field,
        fraction: Int
    ) -> some View {
        TextField(
            title,
            value: value,
            format: .number.precision(.fractionLength(0...fraction))
        )
        .keyboardType(.decimalPad)
        .focused($field, equals: field)
        .onChange(of: self.field) { old, new in
            if old == field, new != field {
                controller.persistSettings()
            }
        }
    }
}
