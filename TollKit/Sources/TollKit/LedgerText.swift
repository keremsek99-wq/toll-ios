import Foundation

public enum LedgerText {
    public static func paid(minutes: Int, pages: Int) -> String {
        "\(minutes) min · \(pages) pg"
    }

    public static func spoken(minutes: Int) -> String {
        "\(minutes) min · spoken"
    }

    public static func spokenNote(statedMinutes: Int, purpose: String) -> String {
        "said \(statedMinutes) min · \(purpose)"
    }

    public static func turnedBack() -> String { "turned back" }

    public static func leftEarly(used: Int, of total: Int) -> String {
        "used \(used) of \(total) min"
    }

    public static func sealBroken(minutes: Int) -> String {
        "seal broken · \(minutes / 60) h"
    }

    public static func accessOff() -> String {
        "Screen Time access was off · noticed now"
    }

    public static func appsRepicked() -> String {
        "apps picked again (tokens reset by iOS)"
    }

    public static func gateRestored() -> String {
        "gate was down · restored"
    }

    public static func loosenAsked() -> String {
        "asked to remove an app · in 24 h"
    }

    public static func loosenApplied() -> String {
        "an app left the toll"
    }

    public static func loosenCancelled() -> String {
        "a removal was cancelled"
    }

    public static func gatesOpen() -> String {
        "the gates are open"
    }
}
