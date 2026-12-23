import Foundation

struct TokenRef: Codable, Equatable, Hashable {
    var kind: String
    var payload: Data
}

struct PassRecord: Codable, Equatable, Identifiable {
    var id: UUID
    var token: TokenRef?
    var displayName: String
    var minutes: Int
    var toll: String
    var pagesCharged: Int?
    var statedMinutes: Int?
    var intention: String?
    var startedAt: Date
    var endsAt: Date
    var activityName: String
    var minutesReached: Int
    var keptLines: [String]
}

struct PendingCrossing: Codable, Equatable {
    var token: TokenRef
    var displayName: String
    var createdAt: Date
}

struct LoosenRequest: Codable, Equatable, Identifiable {
    var id: UUID
    var token: TokenRef
    var requestedAt: Date
    var applyAt: Date
}

struct LedgerEvent: Codable, Equatable, Identifiable {
    var id: UUID
    var at: Date
    var kind: String
    var summary: String
    var note: String?
    var token: TokenRef?
    var dedupeKey: String?
    /// Minutes bought by a paid crossing. Missing on events written before this field existed.
    var minutes: Int?
    /// Shown when the token cannot be resolved (previews, an app removed since). Optional so older snapshots decode.
    var appName: String? = nil
}

struct KeptLine: Codable, Equatable, Identifiable {
    var id: UUID
    var at: Date
    var text: String
    var passageTitle: String
}

struct TollSnapshot: Codable, Equatable {
    var stage: String
    var selectionData: Data?
    var pagesRequired: Int
    var ladderDayKey: String
    var passes: [PassRecord]
    var pending: PendingCrossing?
    var shieldPhase: String
    var notificationsAllowed: Bool
    var lastKnownAuthorized: Bool
    var emergencyUntil: Date?
    var lastEmergencyAt: Date?
    var loosen: [LoosenRequest]
    var events: [LedgerEvent]
    var stepsEnabled: Bool
    var steps: [String: Int]
    var shieldsLive: Bool
    var entitledUntil: Date?
    var keptLines: [KeptLine]
    var needsRepick: Bool
    var paywallDeferred: Bool
    /// Onboarding answers. Optional so snapshots saved by earlier builds still decode.
    var heardFrom: String? = nil
    var scrollBand: String? = nil
    var scrollHours: Int? = nil
    var demoDone: Bool? = nil

    static let empty = TollSnapshot(
        stage: "welcome",
        selectionData: nil,
        pagesRequired: 1,
        ladderDayKey: "",
        passes: [],
        pending: nil,
        shieldPhase: "primary",
        notificationsAllowed: false,
        lastKnownAuthorized: false,
        emergencyUntil: nil,
        lastEmergencyAt: nil,
        loosen: [],
        events: [],
        stepsEnabled: true,
        steps: [:],
        shieldsLive: false,
        entitledUntil: nil,
        keptLines: [],
        needsRepick: false,
        paywallDeferred: false
    )
}

enum LedgerBook {
    static func append(
        kind: String,
        summary: String,
        minutes: Int? = nil,
        note: String? = nil,
        token: TokenRef? = nil,
        dedupeKey: String? = nil,
        at: Date = Date(),
        to snapshot: inout TollSnapshot
    ) {
        if let dedupeKey, snapshot.events.contains(where: { $0.dedupeKey == dedupeKey }) {
            return
        }
        snapshot.events.append(
            LedgerEvent(
                id: UUID(),
                at: at,
                kind: kind,
                summary: summary,
                note: note,
                token: token,
                dedupeKey: dedupeKey,
                minutes: minutes
            )
        )
        if snapshot.events.count > 400 {
            snapshot.events.removeFirst(snapshot.events.count - 400)
        }
    }
}

enum StepCounter {
    static func record(_ name: String, snapshot: inout TollSnapshot) {
        guard snapshot.stepsEnabled else { return }
        snapshot.steps[name, default: 0] += 1
    }
}
