import Foundation
import ManagedSettings
import TollKit
import UserNotifications

final class ShieldActionExtension: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        let ref = TokenCoding.ref(app: application)
        respond(action: action, ref: ref, name: "This app", completion: completionHandler)
    }

    override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        let ref = TokenCoding.ref(web: webDomain)
        respond(action: action, ref: ref, name: "This site", completion: completionHandler)
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        let ref = TokenCoding.ref(category: category)
        respond(action: action, ref: ref, name: "These apps", completion: completionHandler)
    }

    private func respond(action: ShieldAction, ref: TokenRef?, name: String, completion: @escaping (ShieldActionResponse) -> Void) {
        switch action {
        case .primaryButtonPressed:
            primary(ref: ref, name: name, completion: completion)
        case .secondaryButtonPressed:
            secondary(ref: ref, completion: completion)
        @unknown default:
            completion(.close)
        }
    }

    private func primary(ref: TokenRef?, name: String, completion: @escaping (ShieldActionResponse) -> Void) {
        guard let ref else {
            DiagnosticLog.append("token encode failed", subsystem: "action")
            completion(.close)
            return
        }
        var snapshot = SnapshotStore.load()
        if TollConfig.handoffMode == .direct {
            writePending(ref, name: name, snapshot: &snapshot)
            SnapshotStore.save(snapshot)
            DiagnosticLog.append("handoff direct", subsystem: "action")
            completion(.openParentalControlsApp)
            return
        }
        if !snapshot.notificationsAllowed {
            writePending(ref, name: name, snapshot: &snapshot)
            SnapshotStore.save(snapshot)
            DiagnosticLog.append("handoff close, notifications off", subsystem: "action")
            completion(.close)
            return
        }
        writePending(ref, name: name, snapshot: &snapshot)
        snapshot.shieldPhase = "banner"
        SnapshotStore.save(snapshot)
        let content = UNMutableNotificationContent()
        content.title = Copy.notificationTitle
        content.subtitle = Copy.notificationSubtitle(name: name, pages: max(1, snapshot.pagesRequired))
        content.body = Copy.notificationTap
        // knock.wav ships in the app bundle. If iOS cannot find it, it plays the default sound.
        content.sound = UNNotificationSound(named: UNNotificationSoundName("knock.wav"))
        let request = UNNotificationRequest(identifier: "toll.handoff", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                completion(.defer)
            }
        }
    }

    private func secondary(ref: TokenRef?, completion: @escaping (ShieldActionResponse) -> Void) {
        var snapshot = SnapshotStore.load()
        snapshot.pending = nil
        snapshot.shieldPhase = "primary"
        LedgerBook.append(
            kind: "turnedBack",
            summary: LedgerText.turnedBack(),
            token: ref,
            at: Date(),
            to: &snapshot
        )
        StepCounter.record("turned_back", snapshot: &snapshot)
        SnapshotStore.save(snapshot)
        DiagnosticLog.append("turned back", subsystem: "action")
        completion(.close)
    }

    private func writePending(_ ref: TokenRef, name: String, snapshot: inout TollSnapshot) {
        snapshot.pending = PendingCrossing(token: ref, displayName: name, createdAt: Date())
    }
}
