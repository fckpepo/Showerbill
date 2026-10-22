import Foundation

public enum BanhoFormat {
    public static let currencyCode = "BRL"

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
        let safe = value.isFinite ? value : 0
        let rounded = (safe * 100).rounded() / 100
        return Decimal(rounded).formatted(.currency(code: currencyCode).locale(locale))
    }

    /// Symbol for BRL taken from a locale-aware currency format.
    public static var currencySymbol: String {
        let formatted = Decimal(0).formatted(.currency(code: currencyCode))
        let ignored = CharacterSet.decimalDigits.union(CharacterSet(charactersIn: ".,\u{00a0}\u{202f}\u{2007}\u{2009} "))
        let scalars = formatted.unicodeScalars.filter { !ignored.contains($0) }
        let symbol = String(String.UnicodeScalarView(scalars)).trimmingCharacters(in: .whitespaces)
        return symbol.isEmpty ? currencyCode : symbol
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
