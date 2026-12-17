import CoreText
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
    /// Secondary text on a dark tile.
    static let mutedOnDark = Color(red: 183.0 / 255.0, green: 179.0 / 255.0, blue: 204.0 / 255.0)
}

/// Fredoka, bundled under the SIL Open Font License (Toll/Fonts/OFL.txt).
/// If a file is missing the system face is used instead.
enum Fonts {
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom("FredokaLight-Bold", size: size, relativeTo: style)
    }

    static func strong(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("FredokaLight-SemiBold", size: size, relativeTo: style)
    }

    static func medium(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("FredokaLight-Medium", size: size, relativeTo: style)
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
            .foregroundStyle(Theme.ground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.text, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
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
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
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

