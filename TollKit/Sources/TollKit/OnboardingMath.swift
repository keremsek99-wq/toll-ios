import Foundation

/// Where the person says they heard about Toll. Kept on the device.
public enum HeardFrom: String, CaseIterable, Sendable {
    case tiktok
    case instagram
    case youtube
    case friend
    case search
    case other

    public var label: String {
        switch self {
        case .tiktok: return "TikTok"
        case .instagram: return "Instagram"
        case .youtube: return "YouTube"
        case .friend: return "A friend"
        case .search: return "App Store search"
        case .other: return "Somewhere else"
        }
    }
}

/// The person's own guess at daily scrolling. Kept on the device.
public enum ScrollBand: String, CaseIterable, Sendable {
    case oneToTwo
    case threeToFour
    case fiveToSix
    case sevenPlus

    public var label: String {
        switch self {
        case .oneToTwo: return "1–2 hours"
        case .threeToFour: return "3–4 hours"
        case .fiveToSix: return "5–6 hours"
        case .sevenPlus: return "7 hours or more"
        }
    }

    /// The band a whole number of hours falls in.
    public static func containing(hours: Int) -> ScrollBand {
        switch hours {
        case ...2: return .oneToTwo
        case 3...4: return .threeToFour
        case 5...6: return .fiveToSix
        default: return .sevenPlus
        }
    }

    /// The low end of the band, so the yearly figure is never overstated.
    public var hoursPerDay: Int {
        switch self {
        case .oneToTwo: return 1
        case .threeToFour: return 3
        case .fiveToSix: return 5
        case .sevenPlus: return 7
        }
    }
}

public enum OnboardingMath {
    /// Full 24-hour days in a year at a given number of hours a day.
    public static func daysPerYear(hoursPerDay: Int) -> Int {
        guard hoursPerDay > 0 else { return 0 }
        return Int((Double(hoursPerDay) * 365.0 / 24.0).rounded())
    }

    /// Full 24-hour days in a year from measured seconds over the days that had any use.
    public static func daysPerYear(totalSeconds: Double, daysWithUse: Int) -> Int {
        guard totalSeconds > 0, daysWithUse > 0 else { return 0 }
        let hoursPerDay = totalSeconds / 3600.0 / Double(daysWithUse)
        return Int((hoursPerDay * 365.0 / 24.0).rounded())
    }

    /// Whole minutes a day from measured seconds over the days that had any use.
    public static func minutesPerDay(totalSeconds: Double, daysWithUse: Int) -> Int {
        guard totalSeconds > 0, daysWithUse > 0 else { return 0 }
        return Int((totalSeconds / 60.0 / Double(daysWithUse)).rounded())
    }

    /// Share of the year, 0...1, for the bar under the figure.
    public static func yearFraction(hoursPerDay: Int) -> Double {
        guard hoursPerDay > 0 else { return 0 }
        return min(1, Double(hoursPerDay) / 24.0)
    }
}
