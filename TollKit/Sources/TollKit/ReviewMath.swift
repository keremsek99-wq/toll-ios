import Foundation

/// When Toll may ask the system to show the rating prompt.
/// Never during setup, never with a toll waiting, and only once.
public enum ReviewMath {
    public static let minimumDays = 7
    public static let minimumTurnBacks = 5
    public static let minimumWeekTurnBacks = 3

    /// The weekly report is the one place Toll asks. A week since first use, three turn-backs this week,
    /// nothing waiting at the gate, the emergency hour not running, and once per app version.
    public static func shouldAskAtWeekReport(
        firstEventAt: Date?,
        now: Date,
        weekTurnedBack: Int,
        askedVersion: String,
        version: String,
        hasPending: Bool,
        emergencyActive: Bool
    ) -> Bool {
        guard askedVersion != version, !hasPending, !emergencyActive, let firstEventAt else { return false }
        let days = now.timeIntervalSince(firstEventAt) / (24 * 60 * 60)
        return days >= Double(minimumDays) && weekTurnedBack >= minimumWeekTurnBacks
    }

    public static func shouldAsk(
        firstEventAt: Date?,
        now: Date,
        turnedBack: Int,
        alreadyAsked: Bool,
        hasPending: Bool
    ) -> Bool {
        guard !alreadyAsked, !hasPending, let firstEventAt else { return false }
        let days = now.timeIntervalSince(firstEventAt) / (24 * 60 * 60)
        return days >= Double(minimumDays) && turnedBack >= minimumTurnBacks
    }
}
