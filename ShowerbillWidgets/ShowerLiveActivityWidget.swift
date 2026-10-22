import ActivityKit
import ShowerbillKit
import SwiftUI
import WidgetKit

struct ShowerLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ShowerActivityAttributes.self) { context in
            HStack(spacing: 12) {
                Image(systemName: "drop.fill")
                    .font(.title2)
                    .foregroundStyle(Color.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.runningTitle)
                        .font(.headline)
                    Text(context.state.startedAt, style: .timer)
                        .font(.system(.title2, design: .monospaced))
                        .monospacedDigit()
                    Text(L10n.estimate)
                        .font(.caption)
                }
                Spacer()
                Text(context.attributes.presetTitle)
                    .font(.subheadline)
            }
            .padding()
            .activityBackgroundTint(Color.clear)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "drop.fill")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.startedAt, style: .timer)
                        .monospacedDigit()
                        .frame(maxWidth: 72)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("\(L10n.runningTitle) · \(L10n.estimate)")
                        .font(.caption)
                }
            } compactLeading: {
                Image(systemName: "drop.fill")
            } compactTrailing: {
                Text(context.state.startedAt, style: .timer)
                    .monospacedDigit()
                    .frame(maxWidth: 56)
            } minimal: {
                Image(systemName: "drop.fill")
            }
        }
    }
}
