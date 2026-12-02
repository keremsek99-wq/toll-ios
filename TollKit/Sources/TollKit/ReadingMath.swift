import Foundation

public enum ReadingMath {
    public static func wordCount(in text: String) -> Int {
        text.split { $0.isWhitespace }.count
    }

    /// Minimum foreground time. Words divided by 520 wpm, which is twice a typical adult reading speed.
    public static func minimumSeconds(wordCount: Int) -> TimeInterval {
        guard wordCount > 0 else { return 0 }
        return Double(wordCount) / TollConfig.readingWordsPerMinute * 60
    }

    /// Lines the reader may keep. The second half, including the middle line when the count is odd.
    public static func secondHalf(lineCount: Int) -> Range<Int> {
        guard lineCount > 0 else { return 0..<0 }
        return (lineCount / 2)..<lineCount
    }

    public static func pageIsComplete(endHeld: TimeInterval, elapsed: TimeInterval, required: TimeInterval) -> Bool {
        endHeld >= TollConfig.endLineHoldSeconds && elapsed >= required
    }
}
