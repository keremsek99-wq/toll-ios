import FamilyControls
import Foundation
import ManagedSettings

enum Shielding {
    private static let storeName = ManagedSettingsStore.Name(rawValue: "toll")

    static var store: ManagedSettingsStore {
        ManagedSettingsStore(named: storeName)
    }

    static func clear() {
        store.clearAllSettings()
    }

    static func apply(selection: FamilyActivitySelection, unshielded: DecodedTokens) {
        let apps = selection.applicationTokens.subtracting(unshielded.apps)
        let webs = selection.webDomainTokens.subtracting(unshielded.webs)
        let categories = selection.categoryTokens.subtracting(unshielded.categories)
        store.shield.applications = apps.isEmpty ? nil : apps
        store.shield.webDomains = webs.isEmpty ? nil : webs
        store.shield.webDomainCategories = nil
        if categories.isEmpty {
            store.shield.applicationCategories = nil
        } else {
            store.shield.applicationCategories = .specific(categories, except: unshielded.apps)
        }
    }

    static func isMissingExpected(selection: FamilyActivitySelection, unshielded: DecodedTokens) -> Bool {
        let apps = selection.applicationTokens.subtracting(unshielded.apps)
        let webs = selection.webDomainTokens.subtracting(unshielded.webs)
        let categories = selection.categoryTokens.subtracting(unshielded.categories)
        if !apps.isEmpty {
            let current = store.shield.applications ?? []
            if !apps.isSubset(of: current) { return true }
        }
        if !webs.isEmpty {
            let current = store.shield.webDomains ?? []
            if !webs.isSubset(of: current) { return true }
        }
        if !categories.isEmpty && store.shield.applicationCategories == nil {
            return true
        }
        let hasAnything = !selection.applicationTokens.isEmpty || !selection.webDomainTokens.isEmpty || !selection.categoryTokens.isEmpty
        if hasAnything && apps.isEmpty && webs.isEmpty && categories.isEmpty {
            return false
        }
        return false
    }
}
