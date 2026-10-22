import SwiftUI
import ShowerbillKit

struct SettingsView: View {
    @Environment(ShowerController.self) private var controller
    @Environment(EntitlementStore.self) private var entitlements
    @Environment(\.scenePhase) private var scenePhase
    @FocusState private var field: Field?

    private enum Field: Hashable {
        case summer, warm, winter, kWh, bottlePrice, bottleKg, kgPerHour, gasPrice, gasRate, flow, waterPrice, budget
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
                numberField(
                    L10n.cycleBudget,
                    unit: settings.currency.symbol,
                    value: $settings.cycleBudget,
                    field: .budget,
                    fraction: settings.currency.fractionDigits
                )
            } header: {
                Text(L10n.billingSection)
            } footer: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(L10n.billingFooter)
                    Text(L10n.budgetFooter)
                }
            }

            Section {
                Picker(L10n.currencySection, selection: Binding(
                    get: { settings.currency },
                    set: { settings.currency = $0 }
                )) {
                    ForEach(AppCurrency.allCases) { currency in
                        Text(L10n.currencyTitle(currency)).tag(currency)
                    }
                }
                .onChange(of: settings.currencyRaw) { _, _ in
                    controller.persistSettings()
                }
            } header: {
                Text(L10n.currencySection)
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
                    numberField(L10n.summer, unit: ShowerbillFormat.unitSymbol(UnitPower.watts), value: $settings.wattsVerao, field: .summer, fraction: 0)
                    numberField(L10n.warm, unit: ShowerbillFormat.unitSymbol(UnitPower.watts), value: $settings.wattsMorno, field: .warm, fraction: 0)
                    numberField(L10n.winter, unit: ShowerbillFormat.unitSymbol(UnitPower.watts), value: $settings.wattsInverno, field: .winter, fraction: 0)
                    numberField(L10n.priceKWh, unit: ShowerbillFormat.perKilowattHour(settings.currency), value: $settings.pricePerKWh, field: .kWh, fraction: 4)
                    Picker(L10n.defaultTemperature, selection: Binding(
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
                    numberField(L10n.bottlePrice, unit: settings.currency.symbol, value: $settings.bottlePrice, field: .bottlePrice, fraction: 2)
                    numberField(L10n.bottleKg, unit: ShowerbillFormat.perKilogram, value: $settings.bottleKilograms, field: .bottleKg, fraction: 2)
                    numberField(L10n.kgPerHour, unit: ShowerbillFormat.massPerHour, value: $settings.kilogramsPerHour, field: .kgPerHour, fraction: 3)
                    LabeledContent(L10n.pricePerKg(settings.currency)) {
                        Text(ShowerbillFormat.currency(settings.snapshot().pricePerKilogram, currency: settings.currency))
                            .monospacedDigit()
                    }
                } header: {
                    Text(L10n.bottleSection)
                }
            }

            if settings.heat == .piped {
                Section {
                    numberField(L10n.gasPrice, unit: ShowerbillFormat.perCubicMeter(settings.currency), value: $settings.gasPricePerCubicMeter, field: .gasPrice, fraction: 3)
                    numberField(L10n.gasRate, unit: ShowerbillFormat.volumePerHour, value: $settings.cubicMetersPerHour, field: .gasRate, fraction: 3)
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
                    numberField(L10n.flow, unit: ShowerbillFormat.flow, value: $settings.litersPerMinute, field: .flow, fraction: 2)
                    numberField(L10n.waterPrice, unit: ShowerbillFormat.perCubicMeter(settings.currency), value: $settings.waterPricePerCubicMeter, field: .waterPrice, fraction: 3)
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
        .showerbillScrollToolbar()
        .toolbar {
            if #available(iOS 26.0, *) {
                ToolbarSpacer(.flexible, placement: .keyboard)
            }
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
        unit: String,
        value: Binding<Double>,
        field: Field,
        fraction: Int
    ) -> some View {
        LabeledContent {
            HStack(spacing: 6) {
                TextField(
                    "",
                    value: value,
                    format: .number.precision(.fractionLength(0...fraction)).grouping(.automatic),
                    prompt: Text(unit)
                )
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .keyboardType(.decimalPad)
                .focused($field, equals: field)
                .onChange(of: self.field) { old, new in
                    if old == field, new != field {
                        controller.persistSettings()
                    }
                }
                Text(unit)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .layoutPriority(1)
            }
        } label: {
            Text(title)
        }
        .accessibilityElement(children: .combine)
    }
}
