import SwiftUI
import TollKit

/// Building blocks from the concept kit: the paper ground, receipt cards, and the ladder.
/// See docs/design-port.md. The custom fonts are not bundled yet, so these use system faces.

enum Typo {
    static let title = Fonts.display(36)
    static let button = Fonts.strong(18)
    static let receipt = Font.system(.subheadline, design: .monospaced, weight: .regular)
    static let receiptStrong = Font.system(.subheadline, design: .monospaced, weight: .semibold)
    static let kicker = Font.system(.caption, design: .monospaced, weight: .regular)
    static let quote = Font.system(.title3, design: .serif, weight: .regular).italic()
}

struct PaperScreen<Content: View>: View {
    var ground: Color = Theme.ground
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            ground.ignoresSafeArea()
            content()
        }
        .foregroundStyle(Theme.text)
        .tint(Theme.text)
        .preferredColorScheme(.light)
    }
}

/// Primary action on paper and signal grounds.
struct InkButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button)
            .foregroundStyle(isEnabled ? Theme.ground : Theme.text.opacity(0.55))
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? Theme.text : Theme.text.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                if !isEnabled {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(Theme.text.opacity(0.35), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                }
            }
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

/// Secondary action on paper and signal grounds.
struct OutlineButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button)
            .foregroundStyle(Theme.text)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Theme.text, lineWidth: 3)
            )
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct Kicker: View {
    var text: String
    var color: Color = Theme.muted

    var body: some View {
        Text(text)
            .font(Typo.kicker)
            .textCase(.uppercase)
            .tracking(1.2)
            .foregroundStyle(color)
    }
}

private struct HorizontalRule: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// A receipt line: label, dotted leader, value.
struct ReceiptRow: View {
    var label: String
    var value: String

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(label)
                .font(Typo.receipt)
            HorizontalRule()
                .stroke(Theme.muted, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.1, 5]))
                .frame(height: 2)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            Text(value)
                .font(Typo.receiptStrong)
        }
        .accessibilityElement(children: .combine)
    }
}

/// The torn line across a receipt, with a notch on each edge in the colour behind the card.
struct Perforation: View {
    var ground: Color

    var body: some View {
        HorizontalRule()
            .stroke(Theme.line, style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
            .padding(.horizontal, 14)
            .frame(height: 20)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .leading) {
                Circle().fill(ground).frame(width: 20, height: 20).offset(x: -10)
            }
            .overlay(alignment: .trailing) {
                Circle().fill(ground).frame(width: 20, height: 20).offset(x: 10)
            }
            .accessibilityHidden(true)
    }
}

/// A receipt in two parts, split by a perforation.
struct ReceiptCard<Top: View, Bottom: View>: View {
    var ground: Color
    @ViewBuilder var top: () -> Top
    @ViewBuilder var bottom: () -> Bottom

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 11) { top() }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            Perforation(ground: ground)
            VStack(alignment: .leading, spacing: 11) { bottom() }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
        }
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
    }
}

/// One bar per page count. Steps already passed are filled, the next toll is signal, the rest are dashed.
struct LadderView: View {
    var current: Int
    var maximum: Int = TollConfig.maximumPages

    var body: some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(1...max(1, maximum), id: \.self) { step in
                VStack(spacing: 6) {
                    bar(step)
                    Text("\(step)")
                        .font(Typo.kicker)
                        .foregroundStyle(step == current ? Theme.text : Theme.muted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Copy.ladderLabel(current: current, maximum: maximum))
    }

    @ViewBuilder
    private func bar(_ step: Int) -> some View {
        let height = CGFloat(10 + step * 9)
        if step < current {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Theme.text)
                .frame(height: height)
        } else if step == current {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Theme.accent)
                .frame(height: height)
        } else {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .strokeBorder(Theme.muted, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                .frame(height: height)
        }
    }
}

/// A card on the paper ground.
struct SlipSurface<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
    }
}

/// One number with a label. The inked tile is for the number the product is proudest of.
struct StatTile: View {
    var value: String
    var label: String
    var inked = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(Typo.title)
                .foregroundStyle(inked ? Theme.ground : Theme.text)
            Text(label)
                .font(Typo.kicker)
                // A single word stays on one line and shrinks; it is never broken with a hyphen.
                .lineLimit(label.contains(" ") ? 2 : 1)
                .minimumScaleFactor(0.5)
                .allowsTightening(true)
                .foregroundStyle(inked ? Theme.mutedOnDark : Theme.muted)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(inked ? Theme.text : Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
        .accessibilityElement(children: .combine)
    }
}

/// Midnight to midnight. Paid crossings are signal blocks, turn-backs are thin ink ticks.
struct DayStrip: View {
    struct Mark: Identifiable {
        var id: UUID
        /// Position in the day, 0 to 1.
        var start: Double
        /// Share of the day, 0 to 1. Ignored for ticks.
        var width: Double
    }

    var paid: [Mark]
    var turnedBack: [Mark]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .bottomLeading) {
                    Rectangle()
                        .fill(Theme.line.opacity(0.55))
                    ForEach(paid) { mark in
                        Rectangle()
                            .fill(Theme.accent)
                            .frame(width: max(8, geo.size.width * mark.width), height: geo.size.height)
                            .offset(x: geo.size.width * mark.start)
                    }
                    ForEach(turnedBack) { mark in
                        Rectangle()
                            .fill(Theme.text)
                            .frame(width: 3, height: geo.size.height * 0.55)
                            .offset(x: geo.size.width * mark.start)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .bottomLeading)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
            .frame(height: 40)
            HStack {
                Text("00")
                Spacer()
                Text("06")
                Spacer()
                Text("12")
                Spacer()
                Text("18")
                Spacer()
                Text("24")
            }
            .font(Typo.kicker)
            .foregroundStyle(Theme.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Copy.dayStripLabel(paid: paid.count, turnedBack: turnedBack.count))
    }
}

/// A permission or promise row on paper: ink badge, title, detail.
struct PaperIconRow: View {
    var symbol: String
    var title: String
    var detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.body.weight(.medium))
                .foregroundStyle(Theme.ground)
                .frame(width: 28, height: 28)
                .background(Theme.text, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.body.weight(.medium))
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
