import Foundation

public enum BanhoFormat {
    public static let locale = Locale(identifier: "pt_BR")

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

    public static func spoken(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval.rounded(.down)))
        let minutes = total / 60
        let seconds = total % 60
        if minutes > 0 {
            return "\(minutes) minutos e \(seconds) segundos"
        }
        return "\(seconds) segundos"
    }

    public static func currency(_ value: Double) -> String {
        let safe = value.isFinite ? value : 0
        let rounded = (safe * 100).rounded() / 100
        return Decimal(rounded).formatted(
            Decimal.FormatStyle.Currency(code: "BRL").locale(locale)
        )
    }

    public static func watts(_ value: Double) -> String {
        let number = value.formatted(
            .number.locale(locale).precision(.fractionLength(0))
        )
        return "\(number) W"
    }

    public static func cycleSpan(_ cycle: BillingCycle, calendar: Calendar) -> String {
        let lastInstant = cycle.end.addingTimeInterval(-1)
        let style = Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale)
        let start = cycle.start.formatted(style)
        let end = lastInstant.formatted(style)
        return "\(start) – \(end)"
    }
}
