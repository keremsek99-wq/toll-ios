import Foundation
import TollKit

/// Fixture state for simulator screenshots. This file is in the TollPreview target, which is not archived.
@MainActor
enum ScreenFixtures {
    private static let appToken = TokenRef(kind: TokenKind.application, payload: Data())

    static func apply(_ name: String, to model: AppModel) {
        var snapshot = TollSnapshot.empty
        snapshot.stage = "ready"
        snapshot.shieldsLive = true
        snapshot.selectionData = Data([1])
        snapshot.pagesRequired = 3
        snapshot.stepsEnabled = true
        let now = Date()
        switch name {
        case "screen-welcome":
            snapshot.stage = "welcome"
            snapshot.shieldsLive = false
            snapshot.selectionData = nil
        case "screen-honesty":
            snapshot.stage = "honesty"
            snapshot.shieldsLive = false
            snapshot.selectionData = nil
        case "screen-screentime":
            snapshot.stage = "screenTime"
            snapshot.shieldsLive = false
            snapshot.selectionData = nil
        case "screen-pick":
            snapshot.stage = "pick"
            snapshot.shieldsLive = false
            snapshot.selectionData = nil
        case "screen-home-pending":
            snapshot.pending = PendingCrossing(token: appToken, displayName: "Maps", createdAt: now)
        case "screen-home-empty":
            break
        case "screen-home-events":
            snapshot.events = todayEvents(now: now)
            snapshot.keptLines = [
                KeptLine(id: UUID(), at: now, text: "The room is the same.", passageTitle: "Morning kitchen")
            ]
        case "screen-toll":
            snapshot.pending = PendingCrossing(token: appToken, displayName: "Maps", createdAt: now)
            model.routes = [.toll]
        case "store-reading":
            snapshot.pending = PendingCrossing(token: appToken, displayName: "Feed", createdAt: now)
            model.chargedPages = 3
        case "screen-receipt":
            snapshot.passes = [readingPass(now: now)]
            snapshot.events = [paid(at: now, minutes: 15, pages: 3)]
            model.lastGrantMinutes = 15
            model.lastGrantName = "Maps"
            model.lastGrantToken = appToken
            model.routes = [.opened]
        case "screen-ledger":
            snapshot.events = ledgerEvents(now: now)
            model.routes = [.ledger]
        case "screen-week":
            snapshot.events = weekEvents(now: now)
            snapshot.keptLines = [
                KeptLine(id: UUID(), at: now, text: "The room is the same.", passageTitle: "Morning kitchen")
            ]
            model.routes = [.week]
        case "screen-rules":
            model.authApproved = true
            model.routes = [.settings]
        default:
            break
        }
        model.snapshot = snapshot
    }

    private static func todayEvents(now: Date) -> [LedgerEvent] {
        [
            turnedBack(at: time(on: now, hour: 9, minute: 10), app: "Clips"),
            paid(at: time(on: now, hour: 14, minute: 20), minutes: 15, pages: 3, app: "Feed"),
            turnedBack(at: time(on: now, hour: 16, minute: 40), app: "Feed"),
            paid(at: time(on: now, hour: 18, minute: 5), minutes: 5, pages: 1, app: "Videos")
        ]
    }

    private static func ledgerEvents(now: Date) -> [LedgerEvent] {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now) ?? now
        return [turnedBack(at: time(on: yesterday, hour: 11, minute: 0))] + todayEvents(now: now)
    }

    private static func weekEvents(now: Date) -> [LedgerEvent] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        var events: [LedgerEvent] = []
        for offset in [0, 1, 3] {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start), day <= now else { continue }
            events.append(turnedBack(at: time(on: day, hour: 10, minute: 15)))
            events.append(paid(at: time(on: day, hour: 20, minute: 40), minutes: 15, pages: 3))
        }
        return events + todayEvents(now: now)
    }

    private static func readingPass(now: Date) -> PassRecord {
        PassRecord(
            id: UUID(),
            token: appToken,
            displayName: "Maps",
            minutes: 15,
            toll: "reading",
            pagesCharged: 3,
            statedMinutes: nil,
            intention: nil,
            startedAt: now,
            endsAt: now.addingTimeInterval(15 * 60),
            activityName: "preview",
            minutesReached: 0,
            keptLines: ["The room is the same."]
        )
    }

    private static func paid(at date: Date, minutes: Int, pages: Int, app: String? = nil) -> LedgerEvent {
        LedgerEvent(
            id: UUID(),
            at: date,
            kind: "paid",
            summary: LedgerText.paid(minutes: minutes, pages: pages),
            note: nil,
            token: nil,
            dedupeKey: nil,
            minutes: minutes,
            appName: app
        )
    }

    private static func turnedBack(at date: Date, app: String? = nil) -> LedgerEvent {
        LedgerEvent(
            id: UUID(),
            at: date,
            kind: "turnedBack",
            summary: LedgerText.turnedBack(),
            note: nil,
            token: nil,
            dedupeKey: nil,
            minutes: nil,
            appName: app
        )
    }

    private static func time(on day: Date, hour: Int, minute: Int) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }
}
