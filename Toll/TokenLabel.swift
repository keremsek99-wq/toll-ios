import FamilyControls
import SwiftUI

struct TokenLabel: View {
    var token: TokenRef?
    var fallback: String

    var body: some View {
        Group {
            if let token, token.kind == TokenKind.application, let app = TokenCoding.decodeApp(token.payload) {
                Label(app)
            } else if let token, token.kind == TokenKind.webDomain, let web = TokenCoding.decodeWeb(token.payload) {
                Label(web)
            } else if let token, token.kind == TokenKind.category, let category = TokenCoding.decodeCategory(token.payload) {
                Label(category)
            } else {
                Text(fallback)
            }
        }
        .labelStyle(.titleAndIcon)
    }
}
