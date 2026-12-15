import Foundation

public enum PaywallMath {
    /// `floor(100 × (1 − annual / (periodsPerYear × short)))`. Hidden when the result is under 20.
    /// `short` is the price of the shorter plan: 12 periods for monthly, 52 for weekly.
    public static func savePercent(annual: Decimal, short: Decimal, periodsPerYear: Int) -> Int? {
        guard short > 0, periodsPerYear > 0 else { return nil }
        let baseline = (short as NSDecimalNumber).doubleValue * Double(periodsPerYear)
        guard baseline > 0 else { return nil }
        let ratio = (annual as NSDecimalNumber).doubleValue / baseline
        let percent = Int(floor(100 * (1 - ratio)))
        guard percent >= 20 else { return nil }
        return percent
    }

    public static func savePercent(annual: Decimal, monthly: Decimal) -> Int? {
        savePercent(annual: annual, short: monthly, periodsPerYear: 12)
    }
}
