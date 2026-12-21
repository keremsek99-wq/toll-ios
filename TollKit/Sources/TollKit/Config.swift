import Foundation

public enum HandoffMode: String, Sendable {
    /// Shield primary button asks the system to open Toll.
    case direct
    /// Shield primary button posts a local notification, then defers.
    case banner
}

public enum TollConfig {
    public static let appGroupIdentifier = "group.com.keremsekerci.toll"
    /// Name the app and the report extension share for the yearly figure.
    public static let yearFigureContext = "yearFigure"
    public static let yearFigureDays = 7
    public static let annualProductID = "com.keremsekerci.toll.annual"
    public static let monthlyProductID = "com.keremsekerci.toll.monthly"
    public static let weeklyProductID = "com.keremsekerci.toll.weekly"
    /// Every product that grants access. Products missing from the App Store are simply not shown.
    public static let subscriptionProductIDs = [annualProductID, monthlyProductID, weeklyProductID]
    public static let priceFallback = "$39.99"
    /// No ratings or review counts until a real App Store listing exists.
    public static let socialProofEnabled = false
    public static let displayName = "Toll"

    public static let readingPassMinutes = 15
    public static let spokenPassMinutes = 5
    public static let emergencyPassMinutes = 60
    public static let emergencyCooldownDays = 7
    public static let loosenDelayHours = 24

    public static let minimumScheduleSeconds = 15 * 60
    public static let scheduleBufferSeconds = 5
    public static let earlyExitThresholdMinutes = 8
    public static let ladderResetHour = 4
    public static let minimumPages = 1
    public static let maximumPages = 8
    public static let earlyExitPageCeiling = 3

    public static let readingWordsPerMinute = 520.0
    /// Numeric App Store id. Empty until App Store Connect assigns one; the Rate tile stays hidden until then.
    public static let appStoreID = ""
    public static let spokenMinimumSeconds: TimeInterval = 20
    public static let endLineHoldSeconds: TimeInterval = 1

    public static let pageWordMinimum = 180
    public static let pageWordMaximum = 220

    /// Path A is the v1 default. If device test S-05 fails, switch this to `.banner`.
    public static let handoffMode: HandoffMode = .direct

    public static let dayActivityName = "toll.dayReset"
    public static let emergencyActivityName = "toll.emergency"

    public static func passActivityName(_ id: UUID) -> String {
        "toll.pass.\(id.uuidString)"
    }
}
