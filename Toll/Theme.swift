import FamilyControls
import SwiftUI

enum Theme {
    static let ink = Color(red: 16.0 / 255.0, green: 17.0 / 255.0, blue: 14.0 / 255.0)
    static let paper = Color(red: 243.0 / 255.0, green: 240.0 / 255.0, blue: 231.0 / 255.0)
    static let signal = Color(red: 1, green: 90.0 / 255.0, blue: 31.0 / 255.0)
    static let muted = Color(red: 168.0 / 255.0, green: 163.0 / 255.0, blue: 150.0 / 255.0)
    static let line = Color(red: 42.0 / 255.0, green: 44.0 / 255.0, blue: 38.0 / 255.0)
}

struct SignalButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.signal, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct QuietButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body)
            .foregroundStyle(Theme.paper)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct InkScreen<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            Theme.ink.ignoresSafeArea()
            content()
        }
        .foregroundStyle(Theme.paper)
        .tint(Theme.signal)
        .preferredColorScheme(.dark)
    }
}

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
