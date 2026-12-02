import Foundation
import TollKit

enum PassLifecycle {
    @discardableResult
    static func rolloverDay(_ snapshot: inout TollSnapshot, now: Date) -> Bool {
        let today = Ladder.dayKey(for: now)
        if snapshot.ladderDayKey.isEmpty {
            snapshot.ladderDayKey = today
            return false
        }
        guard snapshot.ladderDayKey != today else { return false }
        snapshot.ladderDayKey = today
        snapshot.pagesRequired = TollConfig.minimumPages
        return true
    }

    static func noteThreshold(activityName: String, minute: Int, snapshot: inout TollSnapshot) {
        guard let index = snapshot.passes.firstIndex(where: { $0.activityName == activityName }) else { return }
        if minute > snapshot.passes[index].minutesReached {
            snapshot.passes[index].minutesReached = minute
        }
    }

    static func settle(activityName: String, snapshot: inout TollSnapshot, now: Date) {
        guard let index = snapshot.passes.firstIndex(where: { $0.activityName == activityName }) else { return }
        let pass = snapshot.passes.remove(at: index)
        guard pass.toll == "reading", let charged = pass.pagesCharged else { return }
        let leftEarly = pass.minutesReached < TollConfig.earlyExitThresholdMinutes
        snapshot.pagesRequired = Ladder.resolve(
            current: snapshot.pagesRequired,
            charged: charged,
            leftEarly: leftEarly
        )
        guard leftEarly else { return }
        LedgerBook.append(
            kind: "leftEarly",
            summary: LedgerText.leftEarly(used: pass.minutesReached, of: pass.minutes),
            token: pass.token,
            dedupeKey: "leftEarly:\(pass.id.uuidString)",
            at: now,
            to: &snapshot
        )
    }

    static func settleExpired(snapshot: inout TollSnapshot, now: Date) -> [String] {
        let names = snapshot.passes.filter { $0.endsAt <= now }.map(\.activityName)
        for name in names {
            settle(activityName: name, snapshot: &snapshot, now: now)
        }
        return names
    }

    static func activeTokenRefs(snapshot: TollSnapshot, now: Date) -> [TokenRef] {
        snapshot.passes.compactMap { pass in
            guard pass.endsAt > now else { return nil }
            return pass.token
        }
    }
}
