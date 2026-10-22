import Foundation

/// Currencies the app can label. Amounts are not converted between them.
public enum AppCurrency: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case brl = "BRL"
    case usd = "USD"
    case eur = "EUR"
    case cny = "CNY"
    case gbp = "GBP"
    case jpy = "JPY"

    public var id: String { rawValue }

    /// Locale-independent symbol. USD is `US$` and CNY is `CN¥` so they stay distinct from `$` and `¥`.
    public var symbol: String {
        switch self {
        case .brl: "R$"
        case .usd: "US$"
        case .eur: "€"
        case .cny: "CN¥"
        case .gbp: "£"
        case .jpy: "¥"
        }
    }

    public var fractionDigits: Int {
        self == .jpy ? 0 : 2
    }

    /// The device currency when it is one of the supported codes, otherwise reais.
    public static func preferred(for locale: Locale = .current) -> AppCurrency {
        let identifier = locale.currency?.identifier ?? ""
        return AppCurrency(rawValue: identifier) ?? .brl
    }
}

/// Selected currency symbol with the locale's grouping and decimal separators.
public enum MoneyFormat {
    public static func string(
        _ value: Double,
        currency: AppCurrency,
        locale: Locale = .current
    ) -> String {
        let digits = currency.fractionDigits
        let safe = value.isFinite ? value : 0
        let scale = pow(10, Double(digits))
        let rounded = (safe * scale).rounded() / scale
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        formatter.currencyCode = currency.rawValue
        formatter.currencySymbol = currency.symbol
        formatter.internationalCurrencySymbol = currency.symbol
        formatter.minimumFractionDigits = digits
        formatter.maximumFractionDigits = digits
        if let text = formatter.string(from: NSNumber(value: rounded)) {
            if text.contains(currency.symbol) {
                return text
            }
            if text.contains(currency.rawValue) {
                return text.replacingOccurrences(of: currency.rawValue, with: currency.symbol)
            }
            return text
        }
        return "\(currency.symbol) \(rounded)"
    }
}

public enum ShowerbillFormat {

    /// Whole minutes, abbreviated in the locale ("8 min").
    public static func shortMinutes(_ interval: TimeInterval, locale: Locale = .current) -> String {
        let minutes = Int((max(0, interval.isFinite ? interval : 0) / 60).rounded())
        return Measurement(value: Double(minutes), unit: UnitDuration.minutes)
            .formatted(.measurement(width: .abbreviated, usage: .asProvided).locale(locale))
    }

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

    public static func currency(
        _ value: Double,
        currency: AppCurrency = .brl,
        locale: Locale = .current
    ) -> String {
        MoneyFormat.string(value, currency: currency, locale: locale)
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

    public static func perKilowattHour(_ currency: AppCurrency, locale: Locale = .current) -> String {
        "\(currency.symbol)/\(unitSymbol(UnitEnergy.kilowattHours, locale: locale))"
    }

    public static var perKilogram: String {
        unitSymbol(UnitMass.kilograms)
    }

    public static var massPerHour: String {
        "\(unitSymbol(UnitMass.kilograms))/\(unitSymbol(UnitDuration.hours))"
    }

    public static func perCubicMeter(_ currency: AppCurrency, locale: Locale = .current) -> String {
        "\(currency.symbol)/\(unitSymbol(UnitVolume.cubicMeters, locale: locale))"
    }

    public static func perKilogramPrice(_ currency: AppCurrency, locale: Locale = .current) -> String {
        "\(currency.symbol)/\(unitSymbol(UnitMass.kilograms, locale: locale))"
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
