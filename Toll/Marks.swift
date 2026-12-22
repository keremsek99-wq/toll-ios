import SwiftUI
import TollKit

enum SnapshotLaunch {
    static var isActive: Bool {
        ProcessInfo.processInfo.arguments.contains("-snapshot")
    }

    static var name: String {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-snapshot"), args.indices.contains(index + 1) else {
            return "paywall-try"
        }
        return args[index + 1]
    }
}

/// The toll clerk. Artwork lives in `Clerk.xcassets`, one image per mood, so new art replaces it in one place.
struct ClerkView: View {
    var mood: ClerkMood
    var size: CGFloat = 140

    var body: some View {
        Image(mood.assetName)
            .resizable()
            .scaledToFit()
            .frame(width: size)
            .accessibilityHidden(true)
    }
}

struct GateMark: View {
    var side: CGFloat = 168
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lifted = false

    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.surface)
            HStack(spacing: side * 0.22) {
                post
                post
            }
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Theme.text)
                .frame(width: side * 0.42, height: max(3, side * 0.02))
                .offset(y: barLift)
            TicketGlyph()
                .frame(width: side * 0.26, height: side * 0.16)
                .offset(y: side * 0.16)
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion, !SnapshotLaunch.isActive else {
                lifted = true
                return
            }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                lifted = true
            }
        }
    }

    private var barLift: CGFloat {
        lifted ? -side * 0.11 : -side * 0.02
    }

    private var post: some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(Theme.text.opacity(0.9))
            .frame(width: max(3, side * 0.025), height: side * 0.34)
    }
}

struct TicketGlyph: View {
    var body: some View {
        GeometryReader { geo in
            let radius = geo.size.height * 0.22
            ZStack {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Theme.text)
                Capsule()
                    .fill(Theme.accent)
                    .frame(width: geo.size.width * 0.46, height: max(2, geo.size.height * 0.12))
                Circle()
                    .fill(Theme.surface)
                    .frame(width: geo.size.height * 0.28, height: geo.size.height * 0.28)
                    .offset(x: -geo.size.width * 0.48)
            }
        }
    }
}

struct Surface<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
            )
    }
}

struct IconRow: View {
    var symbol: String
    var title: String
    var detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.body.weight(.medium))
                .foregroundStyle(Theme.accentText)
                .frame(width: 28, height: 28)
                .background(Theme.ground, in: Circle())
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

struct TrialTimeline: View {
    var price: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            node(symbol: "lock.open", title: Copy.paywallToday, detail: Copy.paywallTodayBody, showsLine: true)
            node(symbol: "bell", title: Copy.paywallRemind, detail: Copy.paywallRemindBody, showsLine: true)
            node(symbol: "creditcard", title: Copy.paywallCharge, detail: Copy.paywallChargeBody(price: price), showsLine: false)
        }
    }

    private func node(symbol: String, title: String, detail: String, showsLine: Bool) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Image(systemName: symbol)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.text)
                    .frame(width: 28, height: 28)
                    .background(Theme.accent, in: Circle())
                if showsLine {
                    Rectangle()
                        .fill(Theme.line)
                        .frame(width: 1)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.body.weight(.medium))
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, showsLine ? 18 : 0)
        }
    }
}

struct PriceCard: View {
    var yearly: String
    var monthly: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Copy.yearlyWord)
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.muted)
                .textCase(.uppercase)
                .tracking(1.2)
            Text(yearly)
                .font(Fonts.display(34))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(Copy.perMonth(monthly))
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.accent.opacity(0.55), lineWidth: 1)
        )
    }
}

struct StatPill: View {
    var value: String
    var label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(.title3, design: .rounded).weight(.semibold))
            Text(label)
                .font(.caption2)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// Red and white barrier arm on its post. Decorative.
struct BarrierView: View {
    var height: CGFloat = 20

    var body: some View {
        HStack(spacing: -4) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Theme.text)
                .frame(width: height, height: height * 2.4)
            Canvas { context, size in
                let band = size.height * 1.3
                let lean = size.height * 0.6
                var x = -size.height
                var index = 0
                while x < size.width + size.height {
                    if index % 2 == 0 {
                        var stripe = Path()
                        stripe.move(to: CGPoint(x: x, y: size.height))
                        stripe.addLine(to: CGPoint(x: x + lean, y: 0))
                        stripe.addLine(to: CGPoint(x: x + lean + band, y: 0))
                        stripe.addLine(to: CGPoint(x: x + band, y: size.height))
                        stripe.closeSubpath()
                        context.fill(stripe, with: .color(Theme.accent))
                    }
                    x += band
                    index += 1
                }
            }
            .background(Theme.surface)
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
            .frame(height: height)
        }
        .accessibilityHidden(true)
    }
}

/// The clerk behind the lowered barrier.
struct GateScene: View {
    var mood: ClerkMood
    var size: CGFloat = 170

    var body: some View {
        ZStack(alignment: .bottom) {
            ClerkView(mood: mood, size: size)
                .padding(.bottom, size * 0.16)
            BarrierView(height: max(16, size * 0.12))
        }
        .frame(maxWidth: .infinity)
    }
}

private struct BubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let tail: CGFloat = 12
        let box = CGRect(x: rect.minX, y: rect.minY + tail, width: rect.width, height: rect.height - tail)
        let body = Path(roundedRect: box, cornerRadius: 18, style: .continuous)
        var point = Path()
        point.move(to: CGPoint(x: rect.midX - 13, y: box.minY + 2))
        point.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        point.addLine(to: CGPoint(x: rect.midX + 13, y: box.minY + 2))
        point.closeSubpath()
        return body.union(point)
    }
}

/// What the clerk says. The point of the bubble aims up at him.
struct SpeechBubble: View {
    var text: String

    var body: some View {
        Text(text)
            .font(Fonts.strong(22))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 18)
            .padding(.top, 28)
            .padding(.bottom, 16)
            .background(Theme.surface, in: BubbleShape())
            .overlay(BubbleShape().stroke(Theme.text, style: StrokeStyle(lineWidth: 3, lineJoin: .round)))
    }
}
