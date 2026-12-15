import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings
import TollKit

enum GateError: LocalizedError {
    case monitoringFailed
    case emergencyCoolingDown
    case notEntitled
    case noTarget

    var errorDescription: String? {
        switch self {
        case .monitoringFailed, .noTarget:
            return Copy.timerFailed
        case .emergencyCoolingDown:
            return Copy.emergencyCooling
        case .notEntitled:
            return Copy.productMissing
        }
    }
}

enum GateService {
    static func reconcile(snapshot: inout TollSnapshot, entitled: Bool, approved: Bool, now: Date = Date()) {
        if PassLifecycle.rolloverDay(&snapshot, now: now) {
            DiagnosticLog.append("ladder reset on open", subsystem: "gate")
        }
        applyDueLoosens(snapshot: &snapshot, now: now)

        if snapshot.lastKnownAuthorized && !approved {
            LedgerBook.append(
                kind: "accessOff",
                summary: LedgerText.accessOff(),
                dedupeKey: "accessOff:\(Ladder.dayKey(for: now))",
                at: now,
                to: &snapshot
            )
            snapshot.lastKnownAuthorized = false
            snapshot.selectionData = nil
            snapshot.passes = []
            snapshot.pending = nil
            snapshot.loosen = []
            snapshot.shieldsLive = false
            snapshot.needsRepick = true
            Shielding.clear()
            stopAllMonitoring()
            DiagnosticLog.append("screen time access off", subsystem: "gate")
            return
        }
        if approved {
            snapshot.lastKnownAuthorized = true
            ensureDayMonitoring()
        }

        if !entitled {
            if snapshot.shieldsLive {
                LedgerBook.append(
                    kind: "gatesOpen",
                    summary: LedgerText.gatesOpen(),
                    dedupeKey: "gatesOpen:\(Ladder.dayKey(for: now))",
                    at: now,
                    to: &snapshot
                )
                DiagnosticLog.append("gates open, subscription not active", subsystem: "gate")
            }
            snapshot.shieldsLive = false
            snapshot.passes = []
            Shielding.clear()
            stopPassMonitoring(in: snapshot)
            return
        }

        let emergencyActive = (snapshot.emergencyUntil ?? .distantPast) > now
        if emergencyActive {
            Shielding.clear()
            return
        }
        if snapshot.emergencyUntil != nil {
            snapshot.emergencyUntil = nil
            DiagnosticLog.append("emergency window ended on open", subsystem: "gate")
        }

        let hadActivePass = snapshot.passes.contains { $0.endsAt > now }
        let expired = PassLifecycle.settleExpired(snapshot: &snapshot, now: now)
        stop(expired)

        guard snapshot.shieldsLive, let selection = TokenCoding.decodeSelection(snapshot.selectionData) else {
            return
        }
        let unshielded = TokenCoding.unshielded(from: PassLifecycle.activeTokenRefs(snapshot: snapshot, now: now))
        if !hadActivePass && Shielding.isMissingExpected(selection: selection, unshielded: unshielded) {
            let recent = snapshot.events.last { $0.kind == "gateRestored" && now.timeIntervalSince($0.at) < 600 }
            if recent == nil {
                LedgerBook.append(
                    kind: "gateRestored",
                    summary: LedgerText.gateRestored(),
                    at: now,
                    to: &snapshot
                )
                DiagnosticLog.append("gate was down, restored", subsystem: "gate")
            }
        }
        Shielding.apply(selection: selection, unshielded: unshielded)
    }

    static func raise(snapshot: inout TollSnapshot, now: Date = Date()) {
        guard let selection = TokenCoding.decodeSelection(snapshot.selectionData) else { return }
        snapshot.shieldsLive = true
        snapshot.paywallDeferred = false
        let unshielded = TokenCoding.unshielded(from: PassLifecycle.activeTokenRefs(snapshot: snapshot, now: now))
        Shielding.apply(selection: selection, unshielded: unshielded)
        ensureDayMonitoring()
        DiagnosticLog.append("gate raised", subsystem: "gate")
    }

    static func grant(
        snapshot: inout TollSnapshot,
        token: TokenRef,
        displayName: String,
        toll: String,
        minutes: Int,
        pagesCharged: Int?,
        statedMinutes: Int?,
        intention: String?,
        keptLines: [String],
        now: Date = Date()
    ) throws {
        guard snapshot.shieldsLive else { throw GateError.notEntitled }
        let id = UUID()
        let activity = TollConfig.passActivityName(id)
        let window = ScheduleMath.window(now: now, openMinutes: minutes)
        try startMonitoring(
            activity: activity,
            window: window,
            token: token,
            usageMinutes: toll == "reading" ? TollConfig.earlyExitThresholdMinutes : 0
        )
        let pass = PassRecord(
            id: id,
            token: token,
            displayName: displayName,
            minutes: minutes,
            toll: toll,
            pagesCharged: pagesCharged,
            statedMinutes: statedMinutes,
            intention: intention,
            startedAt: now,
            endsAt: now.addingTimeInterval(TimeInterval(minutes * 60)),
            activityName: activity,
            minutesReached: 0,
            keptLines: keptLines
        )
        snapshot.passes.append(pass)
        snapshot.pending = nil
        snapshot.shieldPhase = "primary"
        let summary = toll == "spoken" ? LedgerText.spoken(minutes: minutes) : LedgerText.paid(minutes: minutes, pages: pagesCharged ?? 0)
        let note = (toll == "spoken" && statedMinutes != nil && intention != nil)
            ? LedgerText.spokenNote(statedMinutes: statedMinutes ?? 0, purpose: intention ?? "")
            : nil
        LedgerBook.append(
            kind: "paid",
            summary: summary,
            minutes: minutes,
            note: note,
            token: token,
            dedupeKey: "paid:\(id.uuidString)",
            at: now,
            to: &snapshot
        )
        for line in keptLines {
            snapshot.keptLines.append(KeptLine(id: UUID(), at: now, text: line, passageTitle: ""))
        }
        StepCounter.record("crossing_paid", snapshot: &snapshot)
        SnapshotStore.save(snapshot)
        if let selection = TokenCoding.decodeSelection(snapshot.selectionData) {
            let unshielded = TokenCoding.unshielded(from: PassLifecycle.activeTokenRefs(snapshot: snapshot, now: now))
            Shielding.apply(selection: selection, unshielded: unshielded)
        }
        DiagnosticLog.append("pass started \(minutes) min \(toll)", subsystem: "gate")
    }

    static func turnBack(snapshot: inout TollSnapshot, now: Date = Date()) {
        let token = snapshot.pending?.token
        snapshot.pending = nil
        snapshot.shieldPhase = "primary"
        LedgerBook.append(
            kind: "turnedBack",
            summary: LedgerText.turnedBack(),
            token: token,
            at: now,
            to: &snapshot
        )
        StepCounter.record("turned_back", snapshot: &snapshot)
        DiagnosticLog.append("turned back in app", subsystem: "gate")
    }

    static func startEmergency(snapshot: inout TollSnapshot, now: Date = Date()) throws {
        guard emergencyAvailable(snapshot: snapshot, now: now) else { throw GateError.emergencyCoolingDown }
        let window = ScheduleMath.window(now: now, openMinutes: TollConfig.emergencyPassMinutes)
        try startMonitoring(activity: TollConfig.emergencyActivityName, window: window, token: nil, usageMinutes: 0)
        snapshot.emergencyUntil = now.addingTimeInterval(TimeInterval(TollConfig.emergencyPassMinutes * 60))
        snapshot.lastEmergencyAt = now
        Shielding.clear()
        LedgerBook.append(
            kind: "sealBroken",
            summary: LedgerText.sealBroken(minutes: TollConfig.emergencyPassMinutes),
            dedupeKey: "seal:\(snapshot.emergencyUntil?.timeIntervalSince1970 ?? 0)",
            at: now,
            to: &snapshot
        )
        SnapshotStore.save(snapshot)
        DiagnosticLog.append("emergency open", subsystem: "gate")
    }

    static func emergencyAvailable(snapshot: TollSnapshot, now: Date = Date()) -> Bool {
        guard let last = snapshot.lastEmergencyAt else { return true }
        let cooldown = Double(TollConfig.emergencyCooldownDays) * 24 * 60 * 60
        return now.timeIntervalSince(last) >= cooldown
    }

    static func updateSelection(_ newSelection: FamilyActivitySelection, snapshot: inout TollSnapshot, now: Date = Date()) {
        let old = TokenCoding.decodeSelection(snapshot.selectionData) ?? FamilyActivitySelection()
        var stored = newSelection
        queueRemovals(old.applicationTokens.subtracting(newSelection.applicationTokens), kind: .application, into: &stored, snapshot: &snapshot, now: now)
        queueRemovals(old.webDomainTokens.subtracting(newSelection.webDomainTokens), kind: .webDomain, into: &stored, snapshot: &snapshot, now: now)
        queueRemovals(old.categoryTokens.subtracting(newSelection.categoryTokens), kind: .category, into: &stored, snapshot: &snapshot, now: now)
        if snapshot.needsRepick {
            LedgerBook.append(
                kind: "appsRepicked",
                summary: LedgerText.appsRepicked(),
                at: now,
                to: &snapshot
            )
            snapshot.needsRepick = false
            DiagnosticLog.append("apps picked again", subsystem: "gate")
        }
        snapshot.selectionData = TokenCoding.encode(selection: stored)
        if snapshot.shieldsLive, let selection = TokenCoding.decodeSelection(snapshot.selectionData) {
            let unshielded = TokenCoding.unshielded(from: PassLifecycle.activeTokenRefs(snapshot: snapshot, now: now))
            Shielding.apply(selection: selection, unshielded: unshielded)
        }
    }

    static func cancelLoosen(_ id: UUID, snapshot: inout TollSnapshot, now: Date = Date()) {
        guard snapshot.loosen.contains(where: { $0.id == id }) else { return }
        snapshot.loosen.removeAll { $0.id == id }
        LedgerBook.append(
            kind: "loosenCancelled",
            summary: LedgerText.loosenCancelled(),
            at: now,
            to: &snapshot
        )
    }

    static func applyDueLoosens(snapshot: inout TollSnapshot, now: Date) {
        guard var selection = TokenCoding.decodeSelection(snapshot.selectionData) else { return }
        var pending: [LoosenRequest] = []
        var changed = false
        for request in snapshot.loosen {
            if request.applyAt > now {
                pending.append(request)
                continue
            }
            TokenCoding.remove(request.token, from: &selection)
            LedgerBook.append(
                kind: "loosenApplied",
                summary: LedgerText.loosenApplied(),
                token: request.token,
                dedupeKey: "loosen:\(request.id.uuidString)",
                at: now,
                to: &snapshot
            )
            changed = true
        }
        guard changed else { return }
        snapshot.loosen = pending
        snapshot.selectionData = TokenCoding.encode(selection: selection)
        DiagnosticLog.append("loosen applied", subsystem: "gate")
    }

    private enum RemovalKind { case application, webDomain, category }

    private static func queueRemovals<T: Hashable>(_ removed: Set<T>, kind: RemovalKind, into selection: inout FamilyActivitySelection, snapshot: inout TollSnapshot, now: Date) {
        for token in removed {
            let ref: TokenRef?
            switch kind {
            case .application:
                guard let token = token as? ApplicationToken else { continue }
                selection.applicationTokens.insert(token)
                ref = TokenCoding.ref(app: token)
            case .webDomain:
                guard let token = token as? WebDomainToken else { continue }
                selection.webDomainTokens.insert(token)
                ref = TokenCoding.ref(web: token)
            case .category:
                guard let token = token as? ActivityCategoryToken else { continue }
                selection.categoryTokens.insert(token)
                ref = TokenCoding.ref(category: token)
            }
            guard let ref else { continue }
            snapshot.loosen.append(
                LoosenRequest(
                    id: UUID(),
                    token: ref,
                    requestedAt: now,
                    applyAt: now.addingTimeInterval(TimeInterval(TollConfig.loosenDelayHours * 60 * 60))
                )
            )
            LedgerBook.append(
                kind: "loosenRequested",
                summary: LedgerText.loosenAsked(),
                token: ref,
                at: now,
                to: &snapshot
            )
        }
    }

    private static func startMonitoring(activity: String, window: ScheduleWindow, token: TokenRef?, usageMinutes: Int) throws {
        let center = DeviceActivityCenter()
        let name = DeviceActivityName(rawValue: activity)
        center.stopMonitoring([name])
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: window.start.hour, minute: window.start.minute, second: window.start.second),
            intervalEnd: DateComponents(hour: window.end.hour, minute: window.end.minute, second: window.end.second),
            repeats: false
        )
        var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
        if usageMinutes > 0, let token {
            let decoded = TokenCoding.unshielded(from: [token])
            for minute in 1...usageMinutes {
                let event = DeviceActivityEvent(
                    applications: decoded.apps,
                    categories: decoded.categories,
                    webDomains: decoded.webs,
                    threshold: DateComponents(minute: minute),
                    includesPastActivity: false
                )
                events[DeviceActivityEvent.Name(rawValue: "minute-\(minute)")] = event
            }
        }
        do {
            try center.startMonitoring(name, during: schedule, events: events)
        } catch {
            DiagnosticLog.append("monitoring failed \(activity) \(error)", subsystem: "gate")
            throw GateError.monitoringFailed
        }
        DiagnosticLog.append(
            "schedule \(activity) \(window.start.hour):\(window.start.minute):\(window.start.second)-\(window.end.hour):\(window.end.minute):\(window.end.second)",
            subsystem: "gate"
        )
    }

    private static func ensureDayMonitoring() {
        let center = DeviceActivityCenter()
        let name = DeviceActivityName(rawValue: TollConfig.dayActivityName)
        if center.activities.contains(name) { return }
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: TollConfig.ladderResetHour, minute: 0, second: 0),
            intervalEnd: DateComponents(hour: 3, minute: 59, second: 0),
            repeats: true
        )
        do {
            try center.startMonitoring(name, during: schedule)
            DiagnosticLog.append("day schedule armed", subsystem: "gate")
        } catch {
            DiagnosticLog.append("day schedule failed \(error)", subsystem: "gate")
        }
    }

    private static func stop(_ names: [String]) {
        guard !names.isEmpty else { return }
        DeviceActivityCenter().stopMonitoring(names.map { DeviceActivityName(rawValue: $0) })
    }

    private static func stopPassMonitoring(in snapshot: TollSnapshot) {
        stop(snapshot.passes.map(\.activityName))
    }

    private static func stopAllMonitoring() {
        let center = DeviceActivityCenter()
        center.stopMonitoring(Array(center.activities))
    }
}
