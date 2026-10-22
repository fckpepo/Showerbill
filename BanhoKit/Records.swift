import Foundation
import SwiftData

@Model
public final class ShowerRecord {
    @Attribute(.unique) public var id: UUID
    public var startedAt: Date
    public var endedAt: Date?
    public var heatKindRaw: String
    public var presetRaw: String
    public var watts: Double
    public var pricePerKWh: Double
    public var kilogramsPerHour: Double
    public var pricePerKilogram: Double
    public var cubicMetersPerHour: Double
    public var gasPricePerCubicMeter: Double
    public var includeWater: Bool
    public var litersPerMinute: Double
    public var waterPricePerCubicMeter: Double
    public var energyCost: Double
    public var waterCost: Double

    public init(
        id: UUID = UUID(),
        startedAt: Date,
        endedAt: Date? = nil,
        inputs: CostInputs,
        presetRaw: String,
        energyCost: Double = 0,
        waterCost: Double = 0
    ) {
        self.id = id
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.heatKindRaw = inputs.heat.rawValue
        self.presetRaw = presetRaw
        self.watts = inputs.watts
        self.pricePerKWh = inputs.pricePerKWh
        self.kilogramsPerHour = inputs.kilogramsPerHour
        self.pricePerKilogram = inputs.pricePerKilogram
        self.cubicMetersPerHour = inputs.cubicMetersPerHour
        self.gasPricePerCubicMeter = inputs.gasPricePerCubicMeter
        self.includeWater = inputs.includeWater
        self.litersPerMinute = inputs.litersPerMinute
        self.waterPricePerCubicMeter = inputs.waterPricePerCubicMeter
        self.energyCost = energyCost
        self.waterCost = waterCost
    }

    public var preset: ElectricPreset {
        ElectricPreset(rawValue: presetRaw) ?? .morno
    }

    public var costInputs: CostInputs {
        CostInputs(
            heat: HeatKind(rawValue: heatKindRaw) ?? .electric,
            watts: watts,
            pricePerKWh: pricePerKWh,
            kilogramsPerHour: kilogramsPerHour,
            pricePerKilogram: pricePerKilogram,
            cubicMetersPerHour: cubicMetersPerHour,
            gasPricePerCubicMeter: gasPricePerCubicMeter,
            includeWater: includeWater,
            litersPerMinute: litersPerMinute,
            waterPricePerCubicMeter: waterPricePerCubicMeter
        )
    }

    public func summary(now: Date) -> ShowerSummary {
        let end = endedAt ?? now
        let duration = max(0, end.timeIntervalSince(startedAt))
        let energy: Double
        let water: Double
        if endedAt != nil {
            energy = energyCost
            water = waterCost
        } else {
            let estimate = CostCalculator.estimate(inputs: costInputs, duration: duration)
            energy = estimate.energy
            water = estimate.water
        }
        return ShowerSummary(
            id: id,
            startedAt: startedAt,
            endedAt: endedAt,
            duration: duration,
            energyCost: energy,
            waterCost: water,
            preset: preset,
            heat: costInputs.heat,
            isComplete: endedAt != nil
        )
    }

    public func payload() -> ShowerPayload {
        ShowerPayload(
            id: id,
            startedAt: startedAt,
            endedAt: endedAt,
            inputs: costInputs,
            presetRaw: presetRaw,
            energyCost: energyCost,
            waterCost: waterCost
        )
    }

    public func apply(_ payload: ShowerPayload) {
        startedAt = payload.startedAt
        endedAt = payload.endedAt
        heatKindRaw = payload.inputs.heat.rawValue
        presetRaw = payload.presetRaw
        watts = payload.inputs.watts
        pricePerKWh = payload.inputs.pricePerKWh
        kilogramsPerHour = payload.inputs.kilogramsPerHour
        pricePerKilogram = payload.inputs.pricePerKilogram
        cubicMetersPerHour = payload.inputs.cubicMetersPerHour
        gasPricePerCubicMeter = payload.inputs.gasPricePerCubicMeter
        includeWater = payload.inputs.includeWater
        litersPerMinute = payload.inputs.litersPerMinute
        waterPricePerCubicMeter = payload.inputs.waterPricePerCubicMeter
        energyCost = payload.energyCost
        waterCost = payload.waterCost
    }
}

@Model
public final class SettingsRecord {
    public var billingResetDay: Int
    public var heatKindRaw: String
    public var presetRaw: String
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
    public var currencyRaw: String = AppCurrency.brl.rawValue
    public var cycleBudget: Double = 0

    public init(snapshot: SettingsSnapshot = .standard) {
        let value = snapshot.clamped()
        billingResetDay = value.billingResetDay
        heatKindRaw = value.heat.rawValue
        presetRaw = value.preset.rawValue
        wattsVerao = value.wattsVerao
        wattsMorno = value.wattsMorno
        wattsInverno = value.wattsInverno
        pricePerKWh = value.pricePerKWh
        bottlePrice = value.bottlePrice
        bottleKilograms = value.bottleKilograms
        kilogramsPerHour = value.kilogramsPerHour
        gasPricePerCubicMeter = value.gasPricePerCubicMeter
        cubicMetersPerHour = value.cubicMetersPerHour
        includeWater = value.includeWater
        litersPerMinute = value.litersPerMinute
        waterPricePerCubicMeter = value.waterPricePerCubicMeter
        currencyRaw = value.currency.rawValue
        cycleBudget = value.cycleBudget
    }

    public var heat: HeatKind {
        get { HeatKind(rawValue: heatKindRaw) ?? .electric }
        set { heatKindRaw = newValue.rawValue }
    }

    public var preset: ElectricPreset {
        get { ElectricPreset(rawValue: presetRaw) ?? .morno }
        set { presetRaw = newValue.rawValue }
    }

    public var currency: AppCurrency {
        get { AppCurrency(rawValue: currencyRaw) ?? .brl }
        set { currencyRaw = newValue.rawValue }
    }

    public func snapshot() -> SettingsSnapshot {
        SettingsSnapshot(
            billingResetDay: billingResetDay,
            heat: heat,
            preset: preset,
            wattsVerao: wattsVerao,
            wattsMorno: wattsMorno,
            wattsInverno: wattsInverno,
            pricePerKWh: pricePerKWh,
            bottlePrice: bottlePrice,
            bottleKilograms: bottleKilograms,
            kilogramsPerHour: kilogramsPerHour,
            gasPricePerCubicMeter: gasPricePerCubicMeter,
            cubicMetersPerHour: cubicMetersPerHour,
            includeWater: includeWater,
            litersPerMinute: litersPerMinute,
            waterPricePerCubicMeter: waterPricePerCubicMeter,
            currency: currency,
            cycleBudget: cycleBudget
        ).clamped()
    }

    public func apply(_ snapshot: SettingsSnapshot) {
        let value = snapshot.clamped()
        billingResetDay = value.billingResetDay
        heat = value.heat
        preset = value.preset
        wattsVerao = value.wattsVerao
        wattsMorno = value.wattsMorno
        wattsInverno = value.wattsInverno
        pricePerKWh = value.pricePerKWh
        bottlePrice = value.bottlePrice
        bottleKilograms = value.bottleKilograms
        kilogramsPerHour = value.kilogramsPerHour
        gasPricePerCubicMeter = value.gasPricePerCubicMeter
        cubicMetersPerHour = value.cubicMetersPerHour
        includeWater = value.includeWater
        litersPerMinute = value.litersPerMinute
        waterPricePerCubicMeter = value.waterPricePerCubicMeter
        currency = value.currency
        cycleBudget = value.cycleBudget
    }
}
