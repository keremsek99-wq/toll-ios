import Foundation

public struct Clock: Equatable, Sendable {
    public var hour: Int
    public var minute: Int
    public var second: Int

    public init(hour: Int, minute: Int, second: Int) {
        self.hour = hour
        self.minute = minute
        self.second = second
    }
}

public struct ScheduleWindow: Equatable, Sendable {
    public var start: Clock
    public var end: Clock

    public init(start: Clock, end: Clock) {
        self.start = start
        self.end = end
    }

    /// Length of the clock interval, wrapping at midnight.
    public var durationSeconds: Int {
        let startSeconds = start.hour * 3600 + start.minute * 60 + start.second
        let endSeconds = end.hour * 3600 + end.minute * 60 + end.second
        var diff = endSeconds - startSeconds
        if diff <= 0 {
            diff += 24 * 3600
        }
        return diff
    }
}

public enum ScheduleMath {
    /// A pass shorter than 15 minutes is backdated so the schedule is still at least 15 minutes,
    /// while the end stays `openMinutes` from now. Longer passes start now and end just after
    /// the open time, so the minimum length is not missed by a rounding second.
    public static func window(now: Date, openMinutes: Int, calendar: Calendar = .current) -> ScheduleWindow {
        let openSeconds = max(60, openMinutes * 60)
        let startDate: Date
        let endDate: Date
        if openSeconds >= TollConfig.minimumScheduleSeconds {
            startDate = now
            endDate = now.addingTimeInterval(TimeInterval(openSeconds + TollConfig.scheduleBufferSeconds))
        } else {
            endDate = now.addingTimeInterval(TimeInterval(openSeconds))
            let span = TollConfig.minimumScheduleSeconds + TollConfig.scheduleBufferSeconds
            startDate = endDate.addingTimeInterval(TimeInterval(-span))
        }
        return ScheduleWindow(start: clock(from: startDate, calendar: calendar), end: clock(from: endDate, calendar: calendar))
    }

    public static func clock(from date: Date, calendar: Calendar = .current) -> Clock {
        let parts = calendar.dateComponents([.hour, .minute, .second], from: date)
        return Clock(hour: parts.hour ?? 0, minute: parts.minute ?? 0, second: parts.second ?? 0)
    }
}
