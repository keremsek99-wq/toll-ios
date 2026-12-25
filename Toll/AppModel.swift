import DeviceActivity
import FamilyControls
import Foundation
import TollKit
import UserNotifications

enum Route: Hashable {
    case toll
    case reading
    case spoken
    case opened
    case ledger
    case week
    case settings
    case diagnostics
    case privacy
    case terms
}

@MainActor
final class AppModel: ObservableObject {
    @Published var snapshot: TollSnapshot
    @Published var routes: [Route] = []
    @Published var wantsPay = false
    @Published var banner: String?
    @Published var authApproved = false
    @Published var suspendReload = false
    @Published var chargedPages = 1
    @Published var lastGrantMinutes = TollConfig.readingPassMinutes
    @Published var lastGrantToken: TokenRef?
    @Published var lastGrantName = "it"

    init() {
        snapshot = SnapshotStore.load()
    }

    func bootstrap(subscriptions: SubscriptionStore) async {
        await refreshAuth()
        await subscriptions.refresh()
        await refreshNotifications()
        syncEntitlement(subscriptions)
        if snapshot.stage == "paywall" {
            StepCounter.record("paywall_shown", snapshot: &snapshot)
            persist()
        }
    }

    func reloadFromDisk(subscriptions: SubscriptionStore) async {
        LiveActivities.endExpired()
        guard !suspendReload else { return }
        snapshot = SnapshotStore.load()
        await refreshAuth()
        await refreshNotifications()
        syncEntitlement(subscriptions)
        if snapshot.pending != nil && snapshot.stage == "ready" && routes.isEmpty {
            wantsPay = true
        }
    }

    func refreshAuth() async {
        authApproved = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func requestScreenTime() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authApproved = AuthorizationCenter.shared.authorizationStatus == .approved
            if authApproved {
                snapshot.lastKnownAuthorized = true
                setStage("pick")
                DiagnosticLog.append("screen time allowed", subsystem: "app")
            }
        } catch {
            authApproved = false
            banner = Copy.homeNeedScreenTime
            DiagnosticLog.append("screen time request failed", subsystem: "app")
        }
    }

    func setStage(_ stage: String) {
        snapshot.stage = stage
        StepCounter.record("onboarding_step", snapshot: &snapshot)
        if stage == "paywall" {
            StepCounter.record("paywall_shown", snapshot: &snapshot)
        }
        persist()
    }

    func skipToHome() {
        snapshot.stage = "ready"
        snapshot.paywallDeferred = true
        snapshot.shieldsLive = false
        persist()
    }

    func saveSelection(_ selection: FamilyActivitySelection) {
        let empty = selection.applicationTokens.isEmpty && selection.webDomainTokens.isEmpty && selection.categoryTokens.isEmpty
        guard !empty else {
            banner = Copy.pickEmpty
            return
        }
        GateService.updateSelection(selection, snapshot: &snapshot)
        persist()
        if snapshot.stage == "pick" {
            setStage("paywall")
        } else if snapshot.shieldsLive {
            GateService.reconcile(snapshot: &snapshot, entitled: true, approved: authApproved)
            persist()
        }
    }

    func recordStep(_ name: String) {
        StepCounter.record(name, snapshot: &snapshot)
        persist()
    }

    var scrollBand: ScrollBand? {
        snapshot.scrollBand.flatMap(ScrollBand.init(rawValue:))
    }

    func answerHeardFrom(_ source: HeardFrom?) {
        snapshot.heardFrom = source?.rawValue
        StepCounter.record("heard_\(source?.rawValue ?? "skipped")", snapshot: &snapshot)
        setStage("hours")
    }

    /// Hours a day from the dial, or the low end of an older band answer.
    var scrollHours: Int? {
        snapshot.scrollHours ?? scrollBand?.hoursPerDay
    }

    func answerHours(_ hours: Int) {
        snapshot.scrollHours = hours
        answerBand(ScrollBand.containing(hours: hours))
    }

    func answerBand(_ band: ScrollBand) {
        snapshot.scrollBand = band.rawValue
        StepCounter.record("band_\(band.rawValue)", snapshot: &snapshot)
        setStage("number")
    }

    func startDemo() {
        StepCounter.record("demo_started", snapshot: &snapshot)
        setStage("demo")
    }

    func finishDemo(completed: Bool) {
        snapshot.demoDone = completed
        StepCounter.record(completed ? "demo_completed" : "demo_skipped", snapshot: &snapshot)
        setStage("honesty")
    }

    func notNow(entitled: Bool) {
        snapshot.stage = "ready"
        snapshot.paywallDeferred = !entitled
        if entitled && authApproved && snapshot.selectionData != nil {
            GateService.raise(snapshot: &snapshot)
        } else if !entitled {
            snapshot.shieldsLive = false
        }
        GateService.reconcile(snapshot: &snapshot, entitled: entitled && !snapshot.paywallDeferred, approved: authApproved)
        persist()
    }

    func syncEntitlement(_ subscriptions: SubscriptionStore) {
        let entitled = subscriptions.isEntitled
        snapshot.entitledUntil = subscriptions.expiration
        let holdGate = entitled && !snapshot.paywallDeferred
        if holdGate && snapshot.stage == "ready" && authApproved && snapshot.selectionData != nil && !snapshot.shieldsLive {
            GateService.raise(snapshot: &snapshot)
        }
        GateService.reconcile(snapshot: &snapshot, entitled: holdGate, approved: authApproved)
        persist()
        Task { await scheduleTrialReminder(expiration: subscriptions.expiration, isTrial: subscriptions.level == .trial) }
    }

    func noteRestored(_ subscriptions: SubscriptionStore) {
        if subscriptions.isEntitled {
            snapshot.paywallDeferred = false
            snapshot.stage = "ready"
        }
        syncEntitlement(subscriptions)
    }

    func purchaseSucceeded(_ subscriptions: SubscriptionStore) {
        snapshot.stage = "ready"
        snapshot.paywallDeferred = false
        if subscriptions.level == .trial {
            StepCounter.record("trial_started", snapshot: &snapshot)
        }
        if authApproved && snapshot.selectionData != nil {
            GateService.raise(snapshot: &snapshot)
            Feedback.play(.stamp)
        }
        GateService.reconcile(snapshot: &snapshot, entitled: true, approved: authApproved)
        persist()
        let expiration = subscriptions.expiration
        let isTrial = subscriptions.level == .trial
        Task {
            // Ask first. The reminder is only scheduled once notifications are allowed.
            await askNotificationsIfNeeded()
            await scheduleTrialReminder(expiration: expiration, isTrial: isTrial)
        }
    }

    func turnBack() {
        GateService.turnBack(snapshot: &snapshot)
        persist()
        Feedback.play(.turnedBack)
        routes.removeAll()
    }

    func beginReading() {
        chargedPages = max(1, snapshot.pagesRequired)
        StepCounter.record("toll_choice_pages", snapshot: &snapshot)
        persist()
        routes.append(.reading)
    }

    func beginSpoken() {
        StepCounter.record("toll_choice_spoken", snapshot: &snapshot)
        persist()
        routes.append(.spoken)
    }

    func completeReading(kept: [String]) {
        guard let pending = snapshot.pending else { return }
        let pages = max(1, chargedPages)
        do {
            try GateService.grant(
                snapshot: &snapshot,
                token: pending.token,
                displayName: pending.displayName,
                toll: "reading",
                minutes: TollConfig.readingPassMinutes,
                pagesCharged: pages,
                statedMinutes: nil,
                intention: nil,
                keptLines: kept
            )
            lastGrantMinutes = TollConfig.readingPassMinutes
            lastGrantToken = pending.token
            lastGrantName = pending.displayName
            banner = nil
            routes.removeAll()
            routes.append(.opened)
            persist()
            startCountdown(appName: pending.displayName)
            Feedback.play(.punch)
            Task { await askNotificationsIfNeeded() }
        } catch {
            banner = error.localizedDescription
            persist()
        }
    }

    func completeSpoken(transcript: String, speechSeconds: TimeInterval) -> String? {
        guard speechSeconds >= TollConfig.spokenMinimumSeconds else {
            return Copy.aLittleLonger
        }
        guard let parsed = IntentionParser.parse(transcript), let pending = snapshot.pending else {
            return Copy.sayItAgain
        }
        do {
            try GateService.grant(
                snapshot: &snapshot,
                token: pending.token,
                displayName: pending.displayName,
                toll: "spoken",
                minutes: TollConfig.spokenPassMinutes,
                pagesCharged: nil,
                statedMinutes: parsed.minutes,
                intention: parsed.purpose,
                keptLines: []
            )
            lastGrantMinutes = TollConfig.spokenPassMinutes
            lastGrantToken = pending.token
            lastGrantName = pending.displayName
            banner = nil
            routes.removeAll()
            routes.append(.opened)
            persist()
            startCountdown(appName: pending.displayName)
            Feedback.play(.punch)
            Task { await askNotificationsIfNeeded() }
            return nil
        } catch {
            banner = error.localizedDescription
            persist()
            return error.localizedDescription
        }
    }

    func startEmergency() {
        do {
            try GateService.startEmergency(snapshot: &snapshot)
            Feedback.play(.stamp)
            banner = nil
            persist()
        } catch {
            banner = error.localizedDescription
        }
    }

    func cancelLoosen(_ id: UUID) {
        GateService.cancelLoosen(id, snapshot: &snapshot)
        persist()
    }

    func setStepsEnabled(_ enabled: Bool) {
        snapshot.stepsEnabled = enabled
        persist()
    }

    func erase() {
        Shielding.clear()
        let center = DeviceActivityCenter()
        center.stopMonitoring(Array(center.activities))
        snapshot = .empty
        snapshot.stage = "welcome"
        persist()
        DiagnosticLog.reset(keeping: "Erased on this iPhone.")
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        routes.removeAll()
        authApproved = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func refreshNotifications() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        let allowed = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional || settings.authorizationStatus == .ephemeral
        if snapshot.notificationsAllowed != allowed {
            snapshot.notificationsAllowed = allowed
            persist()
        }
    }

    private func askNotificationsIfNeeded() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        guard settings.authorizationStatus == .notDetermined else {
            await refreshNotifications()
            return
        }
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        await refreshNotifications()
    }

    private func scheduleTrialReminder(expiration: Date?, isTrial: Bool) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["toll.trial.reminder"])
        guard isTrial, let expiration, snapshot.notificationsAllowed else { return }
        let fire = expiration.addingTimeInterval(-2 * 24 * 60 * 60)
        guard fire > Date().addingTimeInterval(60) else { return }
        let content = UNMutableNotificationContent()
        content.title = Copy.appName
        content.body = Copy.trialReminder
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: "toll.trial.reminder", content: content, trigger: trigger))
    }

    private func persist() {
        SnapshotStore.save(snapshot)
        LiveActivities.refreshWidgets()
    }

    /// Lock screen and Dynamic Island countdown for the crossing just paid.
    private func startCountdown(appName: String) {
        guard let pass = snapshot.passes.last else { return }
        LiveActivities.startPass(appName: appName, toll: pass.toll, startedAt: pass.startedAt, endsAt: pass.endsAt)
    }
}

