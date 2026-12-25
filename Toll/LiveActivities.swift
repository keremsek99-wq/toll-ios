import ActivityKit
import Foundation
import WidgetKit

/// Starts the countdown when a toll is paid and ends countdowns whose time is up.
enum LiveActivities {
    static func startPass(appName: String, toll: String, startedAt: Date, endsAt: Date) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        endAll()
        let state = TollPassAttributes.ContentState(startedAt: startedAt, endsAt: endsAt)
        let content = ActivityContent(state: state, staleDate: endsAt)
        _ = try? Activity.request(attributes: TollPassAttributes(appName: appName, toll: toll), content: content, pushType: nil)
    }

    /// Ends every countdown whose barrier time has passed. Called when the app comes back to the foreground.
    static func endExpired(now: Date = Date()) {
        for activity in Activity<TollPassAttributes>.activities where activity.content.state.endsAt <= now {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
    }

    static func endAll() {
        for activity in Activity<TollPassAttributes>.activities {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
    }

    /// Widgets read the shared snapshot; ask them to redraw after it changes.
    static func refreshWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
