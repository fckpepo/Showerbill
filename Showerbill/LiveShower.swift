import ActivityKit
import ShowerbillKit

enum LiveShower {
    @MainActor
    static func sync(controller: ShowerController) async {
        let activities = Activity<ShowerActivityAttributes>.activities
        guard let active = controller.active else {
            for activity in activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            return
        }
        let state = ShowerActivityAttributes.ContentState(startedAt: active.startedAt)
        let content = ActivityContent(state: state, staleDate: nil)
        if let current = activities.first {
            await current.update(content)
            for extra in activities.dropFirst() {
                await extra.end(nil, dismissalPolicy: .immediate)
            }
            return
        }
        let attributes = ShowerActivityAttributes(
            presetTitle: L10n.presetTitle(active.preset),
            currencyCode: controller.settings.currency.rawValue
        )
        _ = try? Activity.request(attributes: attributes, content: content)
    }
}
