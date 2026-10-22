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
        waterPricePerCubicMeter: Double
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
            waterPricePerCubicMeter: 8.5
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
        return copy
    }

    private func finiteNonNegative(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return max(0, value)
    }
}
