import ActivityKit
import Foundation

/// The paid crossing as a Live Activity: lock screen and Dynamic Island count down to the barrier coming down.
struct TollPassAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var startedAt: Date
        var endsAt: Date
    }

    /// The app behind the gate, as the user's picker named it.
    var appName: String
    /// "reading" or "spoken".
    var toll: String
}
