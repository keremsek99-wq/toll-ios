import CoreText
import SwiftUI

/// Shared colour names. Since Booth Night (17.12.2026) they map onto the night palette in `Night`:
/// screens sit on the night ground, text is white, cards are glass.
enum Theme {
    /// Screen background.
    static let ground = Night.ground
    /// Text and icons.
    static let text = Color.white
    /// Secondary text on the night ground.
    static let muted = Night.mute
    /// Cards: glass on the night ground.
    static let surface = Color.white.opacity(0.07)
    /// Hairlines and bar tracks.
    static let line = Color.white.opacity(0.18)
    /// Fills: bars, badges, marks.
    static let accent = Night.red
    /// Accent-coloured text and icons.
    static let accentText = Night.red
    /// The reading page.
    static let page = Night.paper
    /// Secondary text on a dark tile.
    static let mutedOnDark = Night.mute
}

/// Fredoka, bundled under the SIL Open Font License (Toll/Fonts/OFL.txt).
/// If a file is missing the system face is used instead.
enum Fonts {
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom("TollDisplay-ExtraBold", size: size, relativeTo: style)
    }

    static func strong(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("TollDisplay-SemiBold", size: size, relativeTo: style)
    }

    static func medium(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("TollDisplay-SemiBold", size: size, relativeTo: style)
    }

    private static let registered: Bool = {
        let files = ["Fredoka-Medium", "Fredoka-SemiBold", "Fredoka-Bold",
                     "TollDisplay-ExtraBold", "TollDisplay-SemiBold", "TollLED-Black",
                     "TollRead-Regular", "TollRead-SemiBold", "TollRead-Italic",
                     "TollMono-Regular", "TollMono-ExtraBold"]
        for name in files {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        return true
    }()

    /// Call once at launch, before the first screen is drawn.
    static func register() { _ = registered }
}

struct SignalButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Fonts.strong(18))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Night.red, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? 0.82 : 1) : 0.3)
    }
}

struct QuietButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Fonts.medium(18))
            .foregroundStyle(Theme.text)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(.white.opacity(0.14), lineWidth: 1))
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

