import Foundation
import TollKit

enum AppGroup {
    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: TollConfig.appGroupIdentifier)
    }

    static var snapshotURL: URL? {
        containerURL?.appendingPathComponent("snapshot.plist")
    }

    static var logURL: URL? {
        containerURL?.appendingPathComponent("diagnostics.log")
    }
}
