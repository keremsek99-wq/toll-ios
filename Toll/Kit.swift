import SwiftUI
import TollKit

/// Building blocks from the concept kit: the paper ground, receipt cards, and the ladder.
/// See docs/design-port.md. The custom fonts are not bundled yet, so these use system faces.

enum Typo {
    static let title = Font.system(.largeTitle, design: .default, weight: .semibold)
    static let button = Font.system(.body, design: .default, weight: .semibold)
    static let receipt = Font.system(.subheadline, design: .monospaced, weight: .regular)
    static let receiptStrong = Font.system(.subheadline, design: .monospaced, weight: .semibold)
    static let kicker = Font.system(.caption, design: .monospaced, weight: .regular)
    static let quote = Font.system(.title3, design: .serif, weight: .regular).italic()
}

struct PaperScreen<Content: View>: View {
    var ground: Color = Theme.paper
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            ground.ignoresSafeArea()
            content()
        }
        .foregroundStyle(Theme.ink)
        .tint(Theme.ink)
        .preferredColorScheme(.light)
    }
}

/// Primary action on paper and signal grounds.
struct InkButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button)
            .foregroundStyle(Theme.paper)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Theme.ink, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

/// Secondary action on paper and signal grounds.
struct OutlineButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button)
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Theme.ink, lineWidth: 1.5)
            )
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct Kicker: View {
    var text: String
    var color: Color = Theme.slate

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
                .stroke(Theme.slate, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.1, 5]))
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
            .stroke(Theme.rule, style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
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
        .background(Theme.slip, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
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
                        .foregroundStyle(step == current ? Theme.ink : Theme.slate)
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
                .fill(Theme.rule)
                .frame(height: height)
        } else if step == current {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Theme.signal)
                .frame(height: height)
        } else {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .strokeBorder(Theme.slate, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                .frame(height: height)
        }
    }
}
