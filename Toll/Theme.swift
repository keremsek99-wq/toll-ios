import SwiftUI

enum Theme {
    /// Screen background. "Noon": sun yellow.
    static let ground = Color(red: 1, green: 216.0 / 255.0, blue: 77.0 / 255.0)
    /// Text, icons, and the primary button.
    static let text = Color(red: 27.0 / 255.0, green: 21.0 / 255.0, blue: 48.0 / 255.0)
    /// Secondary text. 5:1 on the ground, more on a surface.
    static let muted = Color(red: 91.0 / 255.0, green: 84.0 / 255.0, blue: 112.0 / 255.0)
    /// Cards.
    static let surface = Color.white
    /// Hairlines and bar tracks.
    static let line = Color(red: 27.0 / 255.0, green: 21.0 / 255.0, blue: 48.0 / 255.0).opacity(0.22)
    /// Fills only: bars, badges, marks. Too light for text on the ground.
    static let accent = Color(red: 1, green: 75.0 / 255.0, blue: 58.0 / 255.0)
    /// Accent-coloured text and icons. Dark enough to read on the ground.
    static let accentText = Color(red: 166.0 / 255.0, green: 27.0 / 255.0, blue: 18.0 / 255.0)
    /// The reading page.
    static let page = Color(red: 1, green: 247.0 / 255.0, blue: 234.0 / 255.0)
}

struct SignalButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .rounded).weight(.semibold))
            .foregroundStyle(Theme.ground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.text, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct QuietButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .rounded).weight(.medium))
            .foregroundStyle(Theme.text)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.text, lineWidth: 2))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct InkScreen<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            Theme.ground.ignoresSafeArea()
            content()
        }
        .foregroundStyle(Theme.text)
        .tint(Theme.text)
        .preferredColorScheme(.light)
    }
}

