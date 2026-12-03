import SwiftUI

enum Theme {
    static let ink = Color(red: 16.0 / 255.0, green: 17.0 / 255.0, blue: 14.0 / 255.0)
    static let paper = Color(red: 241.0 / 255.0, green: 242.0 / 255.0, blue: 238.0 / 255.0)
    /// Receipt and plan cards on paper.
    static let slip = Color(red: 251.0 / 255.0, green: 251.0 / 255.0, blue: 248.0 / 255.0)
    /// Hairlines and passed ladder steps on paper.
    static let rule = Color(red: 201.0 / 255.0, green: 204.0 / 255.0, blue: 195.0 / 255.0)
    /// Secondary text on paper. Use `muted` on ink.
    static let slate = Color(red: 94.0 / 255.0, green: 98.0 / 255.0, blue: 88.0 / 255.0)
    static let signal = Color(red: 1, green: 90.0 / 255.0, blue: 31.0 / 255.0)
    static let muted = Color(red: 168.0 / 255.0, green: 163.0 / 255.0, blue: 150.0 / 255.0)
    static let line = Color(red: 42.0 / 255.0, green: 44.0 / 255.0, blue: 38.0 / 255.0)
    static let card = Color(red: 26.0 / 255.0, green: 28.0 / 255.0, blue: 22.0 / 255.0)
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

