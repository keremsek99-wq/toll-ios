import Darwin
import Foundation

/// Append-only log in the App Group. The shield configuration extension does not compile this file.
enum DiagnosticLog {
    private static let limit = 180_000
    private static let keep = 90_000

    static func append(_ message: String, subsystem: String) {
        let bundleID = Bundle.main.bundleIdentifier ?? ""
        if bundleID.hasSuffix("shieldconfig") { return }
        guard let url = AppGroup.logURL else { return }
        let directory = url.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        rotateIfNeeded(url)
        let stamp = ISO8601DateFormatter().string(from: Date())
        let line = "\(stamp)  \(subsystem)  \(message)\n"
        guard let data = line.data(using: .utf8) else { return }
        let fd = Darwin.open(url.path, O_WRONLY | O_CREAT | O_APPEND, 0o644)
        guard fd >= 0 else { return }
        defer { Darwin.close(fd) }
        data.withUnsafeBytes { buffer in
            guard let base = buffer.baseAddress else { return }
            _ = Darwin.write(fd, base, buffer.count)
        }
    }

    static func text() -> String {
        guard let url = AppGroup.logURL, let data = try? Data(contentsOf: url), !data.isEmpty else {
            return ""
        }
        return String(decoding: data, as: UTF8.self)
    }

    static func reset(keeping message: String) {
        guard let url = AppGroup.logURL else { return }
        let stamp = ISO8601DateFormatter().string(from: Date())
        let line = "\(stamp)  app  \(message)\n"
        try? line.data(using: .utf8)?.write(to: url, options: .atomic)
    }

    private static func rotateIfNeeded(_ url: URL) {
        guard let size = try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int, size > limit else {
            return
        }
        guard let data = try? Data(contentsOf: url) else { return }
        let tail = data.suffix(keep)
        try? tail.write(to: url, options: .atomic)
    }
}
