import Foundation

public enum HeatKind: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case electric
    case glp
    case piped

    public var id: String { rawValue }
}

public enum ElectricPreset: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case verao
    case morno
    case inverno

    public var id: String { rawValue }

    public static let defaultWatts: [ElectricPreset: Double] = [
        .verao: 3200,
        .morno: 4500,
        .inverno: 5500
    ]
}

public struct CostInputs: Equatable, Sendable, Codable {
    public var heat: HeatKind
    public var watts: Double
    public var pricePerKWh: Double
    public var kilogramsPerHour: Double
    public var pricePerKilogram: Double
    public var cubicMetersPerHour: Double
    public var gasPricePerCubicMeter: Double
    public var includeWater: Bool
    public var litersPerMinute: Double
    public var waterPricePerCubicMeter: Double

    public init(
        heat: HeatKind,
        watts: Double,
        pricePerKWh: Double,
        kilogramsPerHour: Double,
        pricePerKilogram: Double,
        cubicMetersPerHour: Double,
        gasPricePerCubicMeter: Double,
        includeWater: Bool,
        litersPerMinute: Double,
        waterPricePerCubicMeter: Double
    ) {
        self.heat = heat
        self.watts = watts
        self.pricePerKWh = pricePerKWh
        self.kilogramsPerHour = kilogramsPerHour
        self.pricePerKilogram = pricePerKilogram
        self.cubicMetersPerHour = cubicMetersPerHour
        self.gasPricePerCubicMeter = gasPricePerCubicMeter
        self.includeWater = includeWater
        self.litersPerMinute = litersPerMinute
        self.waterPricePerCubicMeter = waterPricePerCubicMeter
    }
}

public struct CostEstimate: Equatable, Sendable {
    public var energy: Double
    public var water: Double
    public var duration: TimeInterval

    public var total: Double { energy + water }

    public init(energy: Double, water: Double, duration: TimeInterval) {
        self.energy = energy
        self.water = water
        self.duration = duration
    }
}

public enum CostCalculator {
    /// Elétrico: (W / 1000) × horas × R$/kWh.
    public static func electricCost(watts: Double, hours: Double, pricePerKWh: Double) -> Double {
        sanitized(watts) / 1000 * sanitized(hours) * sanitized(pricePerKWh)
    }

    /// Preço do kg a partir do botijão: preço / kg. Zero se o peso não for positivo.
    public static func pricePerKilogram(bottlePrice: Double, bottleKilograms: Double) -> Double {
        guard bottleKilograms > 0, bottlePrice > 0 else { return 0 }
        return bottlePrice / bottleKilograms
    }

    /// GLP: kg/h × horas × R$/kg.
    public static func glpCost(kilogramsPerHour: Double, hours: Double, pricePerKilogram: Double) -> Double {
        sanitized(kilogramsPerHour) * sanitized(hours) * sanitized(pricePerKilogram)
    }

    /// Gás encanado: m³/h × horas × R$/m³.
    public static func pipedGasCost(cubicMetersPerHour: Double, hours: Double, pricePerCubicMeter: Double) -> Double {
        sanitized(cubicMetersPerHour) * sanitized(hours) * sanitized(pricePerCubicMeter)
    }

    /// Água: (L/min × minutos) / 1000 × R$/m³.
    public static func waterCost(litersPerMinute: Double, minutes: Double, pricePerCubicMeter: Double) -> Double {
        let cubicMeters = sanitized(litersPerMinute) * sanitized(minutes) / 1000
        return cubicMeters * sanitized(pricePerCubicMeter)
    }

    public static func estimate(inputs: CostInputs, duration: TimeInterval) -> CostEstimate {
        let safeDuration = sanitized(duration)
        let hours = safeDuration / 3600
        let minutes = safeDuration / 60
        let energy: Double
        switch inputs.heat {
        case .electric:
            energy = electricCost(watts: inputs.watts, hours: hours, pricePerKWh: inputs.pricePerKWh)
        case .glp:
            energy = glpCost(
                kilogramsPerHour: inputs.kilogramsPerHour,
                hours: hours,
                pricePerKilogram: inputs.pricePerKilogram
            )
        case .piped:
            energy = pipedGasCost(
                cubicMetersPerHour: inputs.cubicMetersPerHour,
                hours: hours,
                pricePerCubicMeter: inputs.gasPricePerCubicMeter
            )
        }
        let water = inputs.includeWater
            ? waterCost(
                litersPerMinute: inputs.litersPerMinute,
                minutes: minutes,
                pricePerCubicMeter: inputs.waterPricePerCubicMeter
            )
            : 0
        return CostEstimate(energy: energy, water: water, duration: safeDuration)
    }

    private static func sanitized(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return max(0, value)
    }
}
