import Foundation

public enum PaywallMath {
    /// `floor(100 × (1 − annual / (12 × monthly)))`. Hidden when the result is under 20.
    public static func savePercent(annual: Decimal, monthly: Decimal) -> Int? {
        guard monthly > 0 else { return nil }
        let baseline = (monthly as NSDecimalNumber).doubleValue * 12
        guard baseline > 0 else { return nil }
        let ratio = (annual as NSDecimalNumber).doubleValue / baseline
        let percent = Int(floor(100 * (1 - ratio)))
        guard percent >= 20 else { return nil }
        return percent
    }
}
