import Foundation

public struct ParsedIntention: Equatable, Sendable {
    public var purpose: String
    public var minutes: Int

    public init(purpose: String, minutes: Int) {
        self.purpose = purpose
        self.minutes = minutes
    }
}

public enum IntentionParser {
    public static func parse(_ raw: String) -> ParsedIntention? {
        let original = raw
            .replacingOccurrences(of: "’", with: "'")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !original.isEmpty else { return nil }
        let text = original.lowercased()
        guard let duration = firstDuration(in: text) else { return nil }
        guard duration.minutes > 0 else { return nil }
        let purpose = purposePhrase(in: text, removing: duration.range)
        guard isPurpose(purpose, source: text, duration: duration.range) else { return nil }
        return ParsedIntention(purpose: purpose, minutes: duration.minutes)
    }

    private struct DurationHit {
        var minutes: Int
        var range: Range<String.Index>
    }

    private static let units: [String: (Int) -> Int] = [
        "hour": { $0 * 60 }, "hours": { $0 * 60 }, "hr": { $0 * 60 }, "hrs": { $0 * 60 },
        "minute": { $0 }, "minutes": { $0 }, "min": { $0 }, "mins": { $0 },
        "second": { seconds in max(1, (seconds + 59) / 60) },
        "seconds": { seconds in max(1, (seconds + 59) / 60) },
        "sec": { seconds in max(1, (seconds + 59) / 60) },
        "secs": { seconds in max(1, (seconds + 59) / 60) }
    ]

    private static let numberWords: [String: Int] = [
        "one": 1, "two": 2, "three": 3, "four": 4, "five": 5,
        "six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10,
        "eleven": 11, "twelve": 12, "thirteen": 13, "fourteen": 14, "fifteen": 15,
        "sixteen": 16, "twenty": 20, "thirty": 30, "forty": 40, "fifty": 50,
        "sixty": 60, "ninety": 90
    ]

    private static func firstDuration(in text: String) -> DurationHit? {
        let phrases: [(String, Int)] = [
            ("half an hour", 30),
            ("an hour and a half", 90),
            ("a couple of hours", 120),
            ("a couple of minutes", 2),
            ("an hour", 60),
            ("a minute", 1)
        ]
        var best: DurationHit?
        for (phrase, minutes) in phrases {
            var search = text.startIndex
            while let range = text.range(of: phrase, range: search..<text.endIndex) {
                if isToken(range, in: text), best == nil || range.lowerBound < best!.range.lowerBound {
                    best = DurationHit(minutes: minutes, range: range)
                }
                search = range.upperBound
            }
        }

        let numberList = numberWords.keys.sorted { $0.count > $1.count }.joined(separator: "|")
        let pattern = #"\b((?:\#(numberList)|[0-9]+)(?:[ -](?:one|two|three|four|five|six|seven|eight|nine))?|a|an)\s+(hours?|hrs?|minutes?|mins?|seconds?|secs?)\b"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return best }
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        for match in matches {
            guard let full = Range(match.range, in: text),
                  let numberRange = Range(match.range(at: 1), in: text),
                  let unitRange = Range(match.range(at: 2), in: text) else { continue }
            let numberToken = String(text[numberRange])
            let unit = String(text[unitRange])
            guard let convert = units[unit], let amount = amount(from: numberToken), amount > 0 else { continue }
            let minutes = convert(amount)
            if best == nil || full.lowerBound < best!.range.lowerBound {
                best = DurationHit(minutes: minutes, range: full)
            }
        }
        return best
    }

    private static func amount(from token: String) -> Int? {
        if let digits = Int(token) { return digits }
        if token == "a" || token == "an" { return 1 }
        let parts = token.split { $0 == " " || $0 == "-" }.map(String.init)
        guard let first = parts.first, let base = numberWords[first] else { return nil }
        if parts.count == 2, let extra = numberWords[parts[1]], base >= 20, extra < 10 {
            return base + extra
        }
        return parts.count == 1 ? base : nil
    }

    private static func isToken(_ range: Range<String.Index>, in text: String) -> Bool {
        if range.lowerBound > text.startIndex {
            let previous = text[text.index(before: range.lowerBound)]
            if previous.isLetter || previous.isNumber { return false }
        }
        if range.upperBound < text.endIndex {
            let next = text[range.upperBound]
            if next.isLetter || next.isNumber { return false }
        }
        return true
    }

    private static func purposePhrase(in text: String, removing range: Range<String.Index>) -> String {
        var stripped = text
        stripped.removeSubrange(range)
        if let clause = clause(in: text, duration: range) {
            return clause
        }
        return trimEdges(tokens(in: stripped)).joined(separator: " ")
    }

    private static func clause(in text: String, duration: Range<String.Index>) -> String? {
        let markers = ["because", "to", "so"]
        var search = text.startIndex
        while search < text.endIndex {
            var found: (marker: String, range: Range<String.Index>)?
            for marker in markers {
                guard let range = text.range(of: marker, range: search..<text.endIndex) else { continue }
                guard isToken(range, in: text) else { continue }
                if found == nil || range.lowerBound < found!.range.lowerBound {
                    found = (marker, range)
                }
            }
            guard let found else { return nil }
            let after = found.range.upperBound
            if duration.contains(found.range.lowerBound) || (after >= duration.lowerBound && found.range.lowerBound < duration.upperBound) {
                search = found.range.upperBound
                continue
            }
            let tail = String(text[after...])
            let words = trimEdges(tokens(in: tail))
            if words.contains(where: { $0.count >= 3 }) {
                return words.joined(separator: " ")
            }
            search = found.range.upperBound
        }
        return nil
    }

    private static func isPurpose(_ purpose: String, source: String, duration: Range<String.Index>) -> Bool {
        let words = purpose.split(separator: " ")
        if words.count >= 2 { return true }
        if words.count == 1, words[0].count >= 3, clause(in: source, duration: duration) != nil {
            return true
        }
        return false
    }

    private static func tokens(in text: String) -> [String] {
        text.split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    private static let edgeWords: Set<String> = [
        "i", "im", "just", "please", "uh", "um", "well", "like", "to", "for", "so",
        "because", "and", "the", "a", "an", "of", "that", "need", "want", "gonna",
        "wanna", "going", "it", "my", "me", "really", "kinda", "sorta"
    ]

    private static func trimEdges(_ words: [String]) -> [String] {
        var copy = words
        while let first = copy.first, edgeWords.contains(first) { copy.removeFirst() }
        while let last = copy.last, edgeWords.contains(last) { copy.removeLast() }
        return copy
    }
}
