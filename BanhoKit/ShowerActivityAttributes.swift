#if os(iOS)
import ActivityKit
import Foundation

public struct ShowerActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        public var startedAt: Date

        public init(startedAt: Date) {
            self.startedAt = startedAt
        }
    }

    public var presetTitle: String
    public var currencyCode: String

    public init(presetTitle: String, currencyCode: String) {
        self.presetTitle = presetTitle
        self.currencyCode = currencyCode
    }

    public var currency: AppCurrency {
        AppCurrency(rawValue: currencyCode) ?? .brl
    }
}
#endif
