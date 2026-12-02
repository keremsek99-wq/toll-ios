import FamilyControls
import Foundation
import ManagedSettings

enum TokenKind {
    static let application = "application"
    static let webDomain = "webDomain"
    static let category = "category"
}

struct DecodedTokens {
    var apps: Set<ApplicationToken> = []
    var webs: Set<WebDomainToken> = []
    var categories: Set<ActivityCategoryToken> = []
}

enum TokenCoding {
    static func ref(app token: ApplicationToken) -> TokenRef? {
        guard let payload = encode(token) else { return nil }
        return TokenRef(kind: TokenKind.application, payload: payload)
    }

    static func ref(web token: WebDomainToken) -> TokenRef? {
        guard let payload = encode(token) else { return nil }
        return TokenRef(kind: TokenKind.webDomain, payload: payload)
    }

    static func ref(category token: ActivityCategoryToken) -> TokenRef? {
        guard let payload = encode(token) else { return nil }
        return TokenRef(kind: TokenKind.category, payload: payload)
    }

    static func decodeApp(_ data: Data) -> ApplicationToken? {
        try? PropertyListDecoder().decode(ApplicationToken.self, from: data)
    }

    static func decodeWeb(_ data: Data) -> WebDomainToken? {
        try? PropertyListDecoder().decode(WebDomainToken.self, from: data)
    }

    static func decodeCategory(_ data: Data) -> ActivityCategoryToken? {
        try? PropertyListDecoder().decode(ActivityCategoryToken.self, from: data)
    }

    static func encode(selection: FamilyActivitySelection) -> Data? {
        try? PropertyListEncoder().encode(selection)
    }

    static func decodeSelection(_ data: Data?) -> FamilyActivitySelection? {
        guard let data, !data.isEmpty else { return nil }
        return try? PropertyListDecoder().decode(FamilyActivitySelection.self, from: data)
    }

    static func unshielded(from refs: [TokenRef]) -> DecodedTokens {
        var decoded = DecodedTokens()
        for ref in refs {
            switch ref.kind {
            case TokenKind.application:
                if let token = decodeApp(ref.payload) { decoded.apps.insert(token) }
            case TokenKind.webDomain:
                if let token = decodeWeb(ref.payload) { decoded.webs.insert(token) }
            case TokenKind.category:
                if let token = decodeCategory(ref.payload) { decoded.categories.insert(token) }
            default:
                break
            }
        }
        return decoded
    }

    static func remove(_ ref: TokenRef, from selection: inout FamilyActivitySelection) {
        switch ref.kind {
        case TokenKind.application:
            if let token = decodeApp(ref.payload) { selection.applicationTokens.remove(token) }
        case TokenKind.webDomain:
            if let token = decodeWeb(ref.payload) { selection.webDomainTokens.remove(token) }
        case TokenKind.category:
            if let token = decodeCategory(ref.payload) { selection.categoryTokens.remove(token) }
        default:
            break
        }
    }

    private static func encode<T: Encodable>(_ value: T) -> Data? {
        try? PropertyListEncoder().encode(value)
    }
}
