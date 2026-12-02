import DeviceActivity
import Foundation
import ManagedSettings
import TollKit

final class MonitorExtension: DeviceActivityMonitor {
    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        var snapshot = SnapshotStore.load()
        if activity.rawValue == TollConfig.dayActivityName {
            if PassLifecycle.rolloverDay(&snapshot, now: Date()) {
                DiagnosticLog.append("ladder reset", subsystem: "monitor")
            }
            SnapshotStore.save(snapshot)
            return
        }
        DiagnosticLog.append("interval start \(activity.rawValue)", subsystem: "monitor")
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        var snapshot = SnapshotStore.load()
        let name = activity.rawValue
        let now = Date()
        if name == TollConfig.emergencyActivityName {
            snapshot.emergencyUntil = nil
            DiagnosticLog.append("emergency ended", subsystem: "monitor")
        } else if name.hasPrefix("toll.pass.") {
            PassLifecycle.settle(activityName: name, snapshot: &snapshot, now: now)
            DiagnosticLog.append("pass ended", subsystem: "monitor")
        }
        reapply(&snapshot, now: now)
        SnapshotStore.save(snapshot)
    }

    override func eventDidReachThreshold(_ event: DeviceActivityEvent.Name, activity: DeviceActivityName) {
        super.eventDidReachThreshold(event, activity: activity)
        let raw = event.rawValue
        let prefix = "minute-"
        guard raw.hasPrefix(prefix), let minute = Int(raw.dropFirst(prefix.count)) else { return }
        var snapshot = SnapshotStore.load()
        PassLifecycle.noteThreshold(activityName: activity.rawValue, minute: minute, snapshot: &snapshot)
        SnapshotStore.save(snapshot)
        if minute == TollConfig.earlyExitThresholdMinutes {
            DiagnosticLog.append("usage reached \(minute) min", subsystem: "monitor")
        }
    }

    private func reapply(_ snapshot: inout TollSnapshot, now: Date) {
        if let until = snapshot.emergencyUntil, until > now {
            Shielding.clear()
            return
        }
        guard snapshot.shieldsLive, let selection = TokenCoding.decodeSelection(snapshot.selectionData) else {
            return
        }
        let refs = PassLifecycle.activeTokenRefs(snapshot: snapshot, now: now)
        Shielding.apply(selection: selection, unshielded: TokenCoding.unshielded(from: refs))
    }
}
