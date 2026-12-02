import Foundation

public enum Ladder {
    public static func dayKey(for date: Date, calendar: Calendar = .current, resetHour: Int = TollConfig.ladderResetHour) -> String {
        let shifted = calendar.date(byAdding: .hour, value: -resetHour, to: date) ?? date
        let parts = calendar.dateComponents([.year, .month, .day], from: shifted)
        let year = parts.year ?? 0
        let month = parts.month ?? 0
        let day = parts.day ?? 0
        return String(format: "%04d-%02d-%02d", year, month, day)
    }

    public static func clamp(_ pages: Int) -> Int {
        min(TollConfig.maximumPages, max(TollConfig.minimumPages, pages))
    }

    /// Next page count after a reading pass settles.
    /// Leaving early does not climb, and a toll above 3 pages drops back to 3.
    public static func resolve(current: Int, charged: Int, leftEarly: Bool) -> Int {
        let current = clamp(current)
        let charged = clamp(charged)
        if leftEarly {
            return min(current, min(charged, TollConfig.earlyExitPageCeiling))
        }
        return min(TollConfig.maximumPages, max(current, charged + 1))
    }
}
