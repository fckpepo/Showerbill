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

    public init(presetTitle: String) {
        self.presetTitle = presetTitle
    }
}
#endif
