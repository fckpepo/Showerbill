import Foundation

public struct SettingsSnapshot: Equatable, Sendable, Codable {
    public var billingResetDay: Int
    public var heat: HeatKind
    public var preset: ElectricPreset
    public var wattsVerao: Double
    public var wattsMorno: Double
    public var wattsInverno: Double
    public var pricePerKWh: Double
    public var bottlePrice: Double
    public var bottleKilograms: Double
    public var kilogramsPerHour: Double
    public var gasPricePerCubicMeter: Double
    public var cubicMetersPerHour: Double
    public var includeWater: Bool
    public var litersPerMinute: Double
    public var waterPricePerCubicMeter: Double
    public var currency: AppCurrency
    /// Cost to stay within for the billing cycle. Zero means the ring stays hidden.
    public var cycleBudget: Double

    public init(
        billingResetDay: Int,
        heat: HeatKind,
        preset: ElectricPreset,
        wattsVerao: Double,
        wattsMorno: Double,
        wattsInverno: Double,
        pricePerKWh: Double,
        bottlePrice: Double,
        bottleKilograms: Double,
        kilogramsPerHour: Double,
        gasPricePerCubicMeter: Double,
        cubicMetersPerHour: Double,
        includeWater: Bool,
        litersPerMinute: Double,
        waterPricePerCubicMeter: Double,
        currency: AppCurrency = .brl,
        cycleBudget: Double = 0
    ) {
        self.billingResetDay = billingResetDay
        self.heat = heat
        self.preset = preset
        self.wattsVerao = wattsVerao
        self.wattsMorno = wattsMorno
        self.wattsInverno = wattsInverno
        self.pricePerKWh = pricePerKWh
        self.bottlePrice = bottlePrice
        self.bottleKilograms = bottleKilograms
        self.kilogramsPerHour = kilogramsPerHour
        self.gasPricePerCubicMeter = gasPricePerCubicMeter
        self.cubicMetersPerHour = cubicMetersPerHour
        self.includeWater = includeWater
        self.litersPerMinute = litersPerMinute
        self.waterPricePerCubicMeter = waterPricePerCubicMeter
        self.currency = currency
        self.cycleBudget = cycleBudget
    }

    public static var standard: SettingsSnapshot {
        SettingsSnapshot(
            billingResetDay: 1,
            heat: .electric,
            preset: .morno,
            wattsVerao: ElectricPreset.defaultWatts[.verao] ?? 3200,
            wattsMorno: ElectricPreset.defaultWatts[.morno] ?? 4500,
            wattsInverno: ElectricPreset.defaultWatts[.inverno] ?? 5500,
            pricePerKWh: 0.95,
            bottlePrice: 120,
            bottleKilograms: 13,
            kilogramsPerHour: 0.8,
            gasPricePerCubicMeter: 7,
            cubicMetersPerHour: 1,
            includeWater: false,
            litersPerMinute: 8,
            waterPricePerCubicMeter: 8.5,
            currency: AppCurrency.preferred()
        )
    }

    public var pricePerKilogram: Double {
        CostCalculator.pricePerKilogram(bottlePrice: bottlePrice, bottleKilograms: bottleKilograms)
    }

    public func watts(for preset: ElectricPreset) -> Double {
        switch preset {
        case .verao: wattsVerao
        case .morno: wattsMorno
        case .inverno: wattsInverno
        }
    }

    public func costInputs(for preset: ElectricPreset? = nil) -> CostInputs {
        let chosen = preset ?? self.preset
        return CostInputs(
            heat: heat,
            watts: max(0, watts(for: chosen)),
            pricePerKWh: max(0, pricePerKWh),
            kilogramsPerHour: max(0, kilogramsPerHour),
            pricePerKilogram: pricePerKilogram,
            cubicMetersPerHour: max(0, cubicMetersPerHour),
            gasPricePerCubicMeter: max(0, gasPricePerCubicMeter),
            includeWater: includeWater,
            litersPerMinute: max(0, litersPerMinute),
            waterPricePerCubicMeter: max(0, waterPricePerCubicMeter)
        )
    }

    public func clamped() -> SettingsSnapshot {
        var copy = self
        copy.billingResetDay = min(max(billingResetDay, 1), 31)
        copy.wattsVerao = finiteNonNegative(wattsVerao)
        copy.wattsMorno = finiteNonNegative(wattsMorno)
        copy.wattsInverno = finiteNonNegative(wattsInverno)
        copy.pricePerKWh = finiteNonNegative(pricePerKWh)
        copy.bottlePrice = finiteNonNegative(bottlePrice)
        copy.bottleKilograms = finiteNonNegative(bottleKilograms)
        copy.kilogramsPerHour = finiteNonNegative(kilogramsPerHour)
        copy.gasPricePerCubicMeter = finiteNonNegative(gasPricePerCubicMeter)
        copy.cubicMetersPerHour = finiteNonNegative(cubicMetersPerHour)
        copy.litersPerMinute = finiteNonNegative(litersPerMinute)
        copy.waterPricePerCubicMeter = finiteNonNegative(waterPricePerCubicMeter)
        copy.cycleBudget = finiteNonNegative(cycleBudget)
        return copy
    }

    private func finiteNonNegative(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return max(0, value)
    }
}

extension SettingsSnapshot {
    private enum CodingKeys: String, CodingKey {
        case billingResetDay, heat, preset, wattsVerao, wattsMorno, wattsInverno
        case pricePerKWh, bottlePrice, bottleKilograms, kilogramsPerHour
        case gasPricePerCubicMeter, cubicMetersPerHour, includeWater
        case litersPerMinute, waterPricePerCubicMeter, currency, cycleBudget
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        billingResetDay = try container.decode(Int.self, forKey: .billingResetDay)
        heat = try container.decode(HeatKind.self, forKey: .heat)
        preset = try container.decode(ElectricPreset.self, forKey: .preset)
        wattsVerao = try container.decode(Double.self, forKey: .wattsVerao)
        wattsMorno = try container.decode(Double.self, forKey: .wattsMorno)
        wattsInverno = try container.decode(Double.self, forKey: .wattsInverno)
        pricePerKWh = try container.decode(Double.self, forKey: .pricePerKWh)
        bottlePrice = try container.decode(Double.self, forKey: .bottlePrice)
        bottleKilograms = try container.decode(Double.self, forKey: .bottleKilograms)
        kilogramsPerHour = try container.decode(Double.self, forKey: .kilogramsPerHour)
        gasPricePerCubicMeter = try container.decode(Double.self, forKey: .gasPricePerCubicMeter)
        cubicMetersPerHour = try container.decode(Double.self, forKey: .cubicMetersPerHour)
        includeWater = try container.decode(Bool.self, forKey: .includeWater)
        litersPerMinute = try container.decode(Double.self, forKey: .litersPerMinute)
        waterPricePerCubicMeter = try container.decode(Double.self, forKey: .waterPricePerCubicMeter)
        // Saved settings from before the picker were reais. A missing key stays BRL.
        if let raw = try container.decodeIfPresent(String.self, forKey: .currency),
           let parsed = AppCurrency(rawValue: raw) {
            currency = parsed
        } else {
            currency = .brl
        }
        // Missing on settings saved before the cycle target existed.
        if let budget = try container.decodeIfPresent(Double.self, forKey: .cycleBudget), budget.isFinite {
            cycleBudget = max(0, budget)
        } else {
            cycleBudget = 0
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(billingResetDay, forKey: .billingResetDay)
        try container.encode(heat, forKey: .heat)
        try container.encode(preset, forKey: .preset)
        try container.encode(wattsVerao, forKey: .wattsVerao)
        try container.encode(wattsMorno, forKey: .wattsMorno)
        try container.encode(wattsInverno, forKey: .wattsInverno)
        try container.encode(pricePerKWh, forKey: .pricePerKWh)
        try container.encode(bottlePrice, forKey: .bottlePrice)
        try container.encode(bottleKilograms, forKey: .bottleKilograms)
        try container.encode(kilogramsPerHour, forKey: .kilogramsPerHour)
        try container.encode(gasPricePerCubicMeter, forKey: .gasPricePerCubicMeter)
        try container.encode(cubicMetersPerHour, forKey: .cubicMetersPerHour)
        try container.encode(includeWater, forKey: .includeWater)
        try container.encode(litersPerMinute, forKey: .litersPerMinute)
        try container.encode(waterPricePerCubicMeter, forKey: .waterPricePerCubicMeter)
        try container.encode(currency.rawValue, forKey: .currency)
        try container.encode(cycleBudget, forKey: .cycleBudget)
    }
}
