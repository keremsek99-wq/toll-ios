import SwiftUI
import TollKit

// Building blocks for the big-number look: one huge word or number per screen,
// secondary detail in a dark sheet, the clerk leaning in from the edge.

/// One huge word or number. It shrinks to fit its line and does not grow with Dynamic Type,
/// so the text under it keeps its room at large text sizes.
struct GiantText: View {
    var text: String
    var size: CGFloat
    var color: Color = Theme.text

    var body: some View {
        Text(text)
            .font(.custom("TollDisplay-ExtraBold", fixedSize: size))
            .tracking(-size / 40)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.3)
    }
}

extension GiantText {
    /// Keeps the drawn size and takes only `height` of layout, so the tall line box of a huge glyph
    /// does not push its neighbours away or shrink the glyph.
    func compact(height: CGFloat) -> some View {
        fixedSize()
            .frame(height: height)
    }
}

/// Dark panel with rounded top corners that runs to the bottom edge of the screen.
struct DarkSheet<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            content()
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(.white)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 36, topTrailingRadius: 36, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

/// Dark full screen with light text and a light status bar.
struct DarkScreen<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            Theme.text.ignoresSafeArea()
            content()
        }
        .foregroundStyle(.white)
        .tint(Night.amber)
        .preferredColorScheme(.dark)
    }
}

/// Primary action on a dark ground.
struct SunButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Night.red, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? 0.82 : 1) : 0.3)
    }
}

/// Secondary action on a dark ground.
struct GhostButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(.white.opacity(0.14), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// One figure with its label, for the dark sheet. Side by side at normal text sizes, stacked rows at large ones.
struct SheetStat: View {
    var value: String
    var label: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    number
                    caption
                    Spacer(minLength: 0)
                }
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    number
                    caption
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var number: some View {
        Text(value)
            .font(Fonts.display(44, relativeTo: .title))
            .foregroundStyle(Night.amber)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }

    private var caption: some View {
        Text(label)
            .font(.subheadline)
            .foregroundStyle(Theme.mutedOnDark)
    }
}

/// A year of dots, the first `marked` of them in the accent colour. Decorative; the number is stated in text.
struct YearDots: View {
    var marked: Int
    private let columns = 25

    var body: some View {
        Canvas { context, size in
            let gap: CGFloat = 4
            let dot = (size.width - gap * CGFloat(columns - 1)) / CGFloat(columns)
            for index in 0..<365 {
                let column = index % columns
                let row = index / columns
                let rect = CGRect(
                    x: CGFloat(column) * (dot + gap),
                    y: CGFloat(row) * (dot + gap),
                    width: dot,
                    height: dot
                )
                let color = index < marked ? Theme.accent : Color.white.opacity(0.12)
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }
        }
        .aspectRatio(CGFloat(columns) / 15, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// Light top with one huge word or number, dark sheet below. Scrolls when the content is taller than the screen,
/// and the sheet always reaches the bottom edge.
struct SplitScreen<Top: View, Sheet: View>: View {
    var ground: Color = Theme.ground
    @ViewBuilder var top: () -> Top
    @ViewBuilder var sheet: () -> Sheet

    var body: some View {
        GeometryReader { geo in
            ZStack {
                VStack(spacing: 0) {
                    ground
                    Theme.text
                }
                .ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        top()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .background(ground)
                        DarkSheet { sheet() }
                            .background(ground)
                    }
                    .frame(minHeight: geo.size.height, alignment: .top)
                }
            }
        }
        .foregroundStyle(Theme.text)
        .tint(Theme.text)
        .preferredColorScheme(.dark)
    }
}

/// Label and value on one line in the dark sheet, with a dashed rule under it.
struct SheetRow: View {
    var label: String
    var value: String

    var body: some View {
        VStack(spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                    .foregroundStyle(Theme.mutedOnDark)
                Spacer(minLength: 12)
                Text(value)
                    .font(Fonts.strong(19))
            }
            Rectangle()
                .fill(Color.white.opacity(0.14))
                .frame(height: 2)
        }
        .accessibilityElement(children: .combine)
    }
}
