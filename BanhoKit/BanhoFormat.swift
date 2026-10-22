import Foundation

/// Reais for every surface. Grouping and decimals follow the locale; the symbol is always `R$`.
public enum BRLFormat {
    public static let code = "BRL"
    public static let symbol = "R$"

    public static func string(_ value: Double, locale: Locale = .current) -> String {
        let safe = value.isFinite ? value : 0
        let rounded = (safe * 100).rounded() / 100
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        formatter.currencyCode = code
        formatter.currencySymbol = symbol
        formatter.internationalCurrencySymbol = symbol
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        if let text = formatter.string(from: NSNumber(value: rounded)) {
            if text.contains(symbol) {
                return text
            }
            if text.contains(code) {
                return text.replacingOccurrences(of: code, with: symbol)
            }
            return text
        }
        return "\(symbol) \(rounded)"
    }
}

public enum BanhoFormat {
    public static let currencyCode = BRLFormat.code

    public static func clock(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval.rounded(.down)))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    public static func spoken(_ interval: TimeInterval, locale: Locale = .current) -> String {
        let formatter = MeasurementFormatter()
        formatter.locale = locale
        formatter.unitOptions = .naturalScale
        formatter.unitStyle = .long
        return formatter.string(from: Measurement(value: max(0, interval), unit: UnitDuration.seconds))
    }

    public static func currency(_ value: Double, locale: Locale = .current) -> String {
        BRLFormat.string(value, locale: locale)
    }

    /// Always `R$`, including locales whose currency format would print `BRL`.
    public static var currencySymbol: String {
        BRLFormat.symbol
    }

    public static func watts(_ value: Double, locale: Locale = .current) -> String {
        let safe = value.isFinite ? max(0, value) : 0
        return Measurement(value: safe, unit: UnitPower.watts)
            .formatted(.measurement(width: .abbreviated, usage: .asProvided).locale(locale))
    }

    public static func unitSymbol(_ unit: Dimension, locale: Locale = .current) -> String {
        let formatter = MeasurementFormatter()
        formatter.locale = locale
        formatter.unitOptions = .providedUnit
        formatter.unitStyle = .short
        return formatter.string(from: unit)
    }

    public static var perKilowattHour: String {
        "\(currencySymbol)/\(unitSymbol(UnitEnergy.kilowattHours))"
    }

    public static var perKilogram: String {
        unitSymbol(UnitMass.kilograms)
    }

    public static var massPerHour: String {
        "\(unitSymbol(UnitMass.kilograms))/\(unitSymbol(UnitDuration.hours))"
    }

    public static var perCubicMeter: String {
        "\(currencySymbol)/\(unitSymbol(UnitVolume.cubicMeters))"
    }

    public static var volumePerHour: String {
        "\(unitSymbol(UnitVolume.cubicMeters))/\(unitSymbol(UnitDuration.hours))"
    }

    public static var flow: String {
        "\(unitSymbol(UnitVolume.liters))/\(unitSymbol(UnitDuration.minutes))"
    }

    public static func cycleSpan(_ cycle: BillingCycle, calendar: Calendar) -> String {
        let lastInstant = cycle.end.addingTimeInterval(-1)
        let style = Date.FormatStyle(date: .abbreviated, time: .omitted)
        let start = cycle.start.formatted(style)
        let end = lastInstant.formatted(style)
        return "\(start) – \(end)"
    }
}
