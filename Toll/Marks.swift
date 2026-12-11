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
                    .stroke(Theme.line, lineWidth: 1)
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
                .font(.system(size: 34, weight: .bold, design: .rounded))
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
