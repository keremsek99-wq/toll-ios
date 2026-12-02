import Foundation

enum SnapshotStore {
    static func load() -> TollSnapshot {
        guard let url = AppGroup.snapshotURL else { return .empty }
        var decoded = TollSnapshot.empty
        var coordinationError: NSError?
        NSFileCoordinator(filePresenter: nil).coordinate(readingItemAt: url, options: [], error: &coordinationError) { readURL in
            guard let data = try? Data(contentsOf: readURL), !data.isEmpty else { return }
            if let snapshot = try? PropertyListDecoder().decode(TollSnapshot.self, from: data) {
                decoded = snapshot
            }
        }
        return decoded
    }

    @discardableResult
    static func save(_ snapshot: TollSnapshot) -> Bool {
        guard let url = AppGroup.snapshotURL else { return false }
        guard let data = try? PropertyListEncoder().encode(snapshot) else { return false }
        let directory = url.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var wrote = false
        var coordinationError: NSError?
        NSFileCoordinator(filePresenter: nil).coordinate(writingItemAt: url, options: .forReplacing, error: &coordinationError) { writeURL in
            do {
                try data.write(to: writeURL, options: .atomic)
                wrote = true
            } catch {
                wrote = false
            }
        }
        return wrote && coordinationError == nil
    }
}
