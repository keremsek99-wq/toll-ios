import Foundation

/// The toll clerk's mood. It follows the toll: the more pages the next crossing costs, the worse he looks.
public enum ClerkMood: String, CaseIterable, Sendable {
    case dozing
    case fresh
    case bored
    case sigh
    case frazzled
    case gone
    case calm

    /// Asset name in `Clerk.xcassets`.
    public var assetName: String { "clerk-\(rawValue)" }

    /// Mood at the gate, from the pages the crossing costs (1...8).
    public static func atGate(pages: Int) -> ClerkMood {
        switch pages {
        case ...2: return .fresh
        case 3...4: return .bored
        case 5...6: return .sigh
        case 7: return .frazzled
        default: return .gone
        }
    }

    /// Mood on the home screen. A toll still at one page means a quiet booth.
    public static func atHome(pages: Int) -> ClerkMood {
        pages <= 1 ? .dozing : atGate(pages: pages)
    }
}
