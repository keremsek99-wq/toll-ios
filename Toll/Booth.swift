import SwiftUI
import TollKit

/// "Booth Night": a toll plaza at night. Plum ground, cream objects, sodium-amber light, signal red for the
/// barrier and the main action, green only for a U-turn and an open barrier.
enum Night {
    static let ground = Color(red: 18 / 255, green: 15 / 255, blue: 28 / 255)
    static let groundTop = Color(red: 34 / 255, green: 27 / 255, blue: 54 / 255)
    static let groundLow = Color(red: 11 / 255, green: 9 / 255, blue: 18 / 255)
    static let cream = Color(red: 243 / 255, green: 237 / 255, blue: 226 / 255)
    static let paper = Color(red: 251 / 255, green: 247 / 255, blue: 239 / 255)
    static let sill = Color(red: 217 / 255, green: 207 / 255, blue: 189 / 255)
    static let ink = Color(red: 27 / 255, green: 21 / 255, blue: 48 / 255)
    static let amber = Color(red: 1, green: 163 / 255, blue: 71 / 255)
    static let red = Color(red: 1, green: 75 / 255, blue: 58 / 255)
    static let green = Color(red: 59 / 255, green: 227 / 255, blue: 139 / 255)
    /// Secondary text on the night ground (about 7:1).
    static let mute = Color(red: 166 / 255, green: 160 / 255, blue: 188 / 255)
    /// Secondary text on paper and cream.
    static let inkMute = Color(red: 91 / 255, green: 84 / 255, blue: 112 / 255)
    static let glass = Color(red: 44 / 255, green: 39 / 255, blue: 66 / 255)
    static let ember = Color(red: 122 / 255, green: 74 / 255, blue: 85 / 255)
    static let ledBack = Color(red: 7 / 255, green: 6 / 255, blue: 11 / 255)
    static let fur = Color(red: 169 / 255, green: 165 / 255, blue: 189 / 255)
}

/// Bundled faces (Toll/Fonts/README.md). Every size scales with Dynamic Type through `relativeTo`.
enum NightType {
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .custom("TollDisplay-ExtraBold", size: size, relativeTo: style)
    }

    static func strong(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("TollDisplay-SemiBold", size: size, relativeTo: style)
    }

    static func led(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .custom("TollLED-Black", size: size, relativeTo: style)
    }

    /// LED digits that keep their size: signs do not grow, the text around them does.
    static func ledFixed(_ size: CGFloat) -> Font {
        .custom("TollLED-Black", fixedSize: size)
    }

    static func read(_ size: CGFloat = 19) -> Font {
        .custom("TollRead-Regular", size: size, relativeTo: .body)
    }

    static func readTitle(_ size: CGFloat = 27) -> Font {
        .custom("TollRead-SemiBold", size: size, relativeTo: .title2)
    }

    static func quote(_ size: CGFloat = 18) -> Font {
        .custom("TollRead-Italic", size: size, relativeTo: .body)
    }

    static func mono(_ size: CGFloat = 13, relativeTo style: Font.TextStyle = .footnote) -> Font {
        .custom("TollMono-Regular", size: size, relativeTo: style)
    }

    static func monoBold(_ size: CGFloat = 13, relativeTo style: Font.TextStyle = .footnote) -> Font {
        .custom("TollMono-ExtraBold", size: size, relativeTo: style)
    }
}

/// The plaza at night: a plum gradient with a sodium lamp glowing somewhere above.
struct NightScreen<Content: View>: View {
    var lamp: UnitPoint = UnitPoint(x: 0.8, y: 0.02)
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            LinearGradient(colors: [Night.groundTop, Night.ground, Night.groundLow], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            RadialGradient(colors: [Night.amber.opacity(0.30), Night.amber.opacity(0.10), .clear], center: lamp, startRadius: 0, endRadius: 360)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            content()
        }
        .foregroundStyle(.white)
        .tint(Night.amber)
        .preferredColorScheme(.dark)
    }
}

/// Red and cream stripes: the booth roof and the barrier arm share them.
struct Stripes: View {
    var band: CGFloat = 22

    var body: some View {
        Canvas { context, size in
            var x: CGFloat = 0
            var red = true
            while x < size.width {
                context.fill(Path(CGRect(x: x, y: 0, width: band, height: size.height)), with: .color(red ? Night.red : Night.cream))
                x += band
                red.toggle()
            }
        }
    }
}

struct BoothRoof: View {
    var height: CGFloat = 26

    var body: some View {
        Stripes(band: 24)
            .frame(height: height)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: height / 2, bottomLeadingRadius: 6, bottomTrailingRadius: 6, topTrailingRadius: height / 2, style: .continuous))
            .overlay(alignment: .bottom) {
                Rectangle().fill(.black.opacity(0.18)).frame(height: 5)
            }
            .shadow(color: .black.opacity(0.35), radius: 7, y: 6)
            .accessibilityHidden(true)
    }
}

/// The booth window: the raccoon leans on the counter, paws over the sill, lit from above.
struct BoothWindow: View {
    var mood: ClerkMood
    var height: CGFloat
    /// Width of the clerk as a share of the window width.
    var fill: CGFloat = 0.78

    var body: some View {
        GeometryReader { geo in
            let clerk = min(geo.size.width * fill, (height - 26) * 1.12)
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Night.cream)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(RadialGradient(colors: [Night.amber.opacity(0.95), Night.ember.opacity(0.9), Night.glass], center: .top, startRadius: 0, endRadius: height * 1.05))
                    .overlay(alignment: .bottom) {
                        ClerkView(mood: mood, size: clerk)
                            .offset(y: clerk * 0.094)
                    }
                    .overlay(alignment: .topLeading) {
                        // Reflection on the glass.
                        Path { path in
                            path.move(to: CGPoint(x: 10, y: 0))
                            path.addLine(to: CGPoint(x: geo.size.width * 0.3, y: 0))
                            path.addLine(to: CGPoint(x: 0, y: height * 0.55))
                            path.addLine(to: CGPoint(x: 0, y: 10))
                        }
                        .fill(.white.opacity(0.10))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(.black.opacity(0.25), lineWidth: 3))
                    .padding(8)
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(Night.sill)
                    .frame(height: 18)
                    .padding(.horizontal, -6)
                HStack(spacing: clerk * 0.185) {
                    paw(clerk)
                    paw(clerk)
                }
                .padding(.bottom, 18 - clerk * 0.035)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Copy.clerkLabel(mood))
    }

    private func paw(_ clerk: CGFloat) -> some View {
        Ellipse()
            .fill(Night.fur)
            .overlay(Ellipse().strokeBorder(Night.ink, lineWidth: max(2, clerk * 0.027)))
            .frame(width: clerk * 0.13, height: clerk * 0.093)
    }
}

/// A dot-matrix sign: black, faint pixel grid, amber glow.
struct LEDPanel<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Night.ledBack)
                    .overlay {
                        Canvas { context, size in
                            var y: CGFloat = 2
                            while y < size.height {
                                var x: CGFloat = 2
                                while x < size.width {
                                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 1, height: 1)), with: .color(.white.opacity(0.05)))
                                    x += 4
                                }
                                y += 4
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityHidden(true)
                    }
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.white.opacity(0.10), lineWidth: 1))
                    .shadow(color: .black.opacity(0.45), radius: 14, y: 10)
            }
    }
}

struct LEDText: View {
    var text: String
    var size: CGFloat
    var color: Color = Night.amber
    var fixed = false

    var body: some View {
        Text(text)
            .font(fixed ? NightType.ledFixed(size) : NightType.led(size))
            .foregroundStyle(color)
            .shadow(color: color.opacity(0.65), radius: 6)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}

/// The barrier arm. 0 degrees is down, -80 is up. Pivot on the leading end.
struct BarrierArm: View {
    var angle: Double
    var length: CGFloat
    var thickness: CGFloat = 16

    var body: some View {
        ZStack(alignment: .leading) {
            Stripes(band: 22)
                .frame(width: length, height: thickness)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.4), radius: 7, y: 6)
                .rotationEffect(.degrees(angle), anchor: UnitPoint(x: thickness / 2 / length, y: 0.5))
            Circle()
                .fill(Night.cream)
                .overlay(Circle().fill(.black.opacity(0.18)).padding(.top, thickness))
                .clipShape(Circle())
                .frame(width: thickness + 16, height: thickness + 16)
                .offset(x: -8)
        }
        .frame(width: length, height: thickness, alignment: .leading)
        .accessibilityHidden(true)
    }
}

/// Glass card on the night ground.
struct GlassCard<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(.white.opacity(0.13), lineWidth: 1))
            .shadow(color: .black.opacity(0.3), radius: 18, y: 14)
    }
}

struct NightChip: View {
    var text: String
    var ground: Color
    var ink: Color
    var systemImage: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage).font(.caption2.weight(.bold))
            }
            Text(text)
        }
        .font(.caption.weight(.bold))
        .foregroundStyle(ink)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(ground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .fixedSize()
    }
}

/// Speech bubble with a tail on the lower left.
struct ClerkBubble: View {
    var text: String

    var body: some View {
        Text(text)
            .font(NightType.strong(15, relativeTo: .subheadline))
            .foregroundStyle(Night.ink)
            .padding(.horizontal, 13)
            .padding(.vertical, 10)
            .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(alignment: .bottomLeading) {
                Rectangle()
                    .fill(.white)
                    .frame(width: 14, height: 14)
                    .rotationEffect(.degrees(45))
                    .offset(x: 22, y: 7)
            }
            .shadow(color: .black.opacity(0.35), radius: 12, y: 8)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Primary action on the night ground.
struct SignalRedButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(NightType.display(18, relativeTo: .headline))
            .foregroundStyle(isEnabled ? .white : Night.mute)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? Night.red : .white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                if !isEnabled {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(.white.opacity(0.25), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                }
            }
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct CreamButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(NightType.display(18, relativeTo: .headline))
            .foregroundStyle(Night.ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Night.cream, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct GlassButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(.white.opacity(configuration.isPressed ? 0.12 : 0.07), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(.white.opacity(0.13), lineWidth: 1))
    }
}

/// A payment lane at the gate. Hold to lift the barrier: the ring fills, the phone ticks, then it commits.
/// VoiceOver and Switch Control get a plain action that commits at once.
struct LaneCard: View {
    var title: String
    var detail: String
    var minutes: String
    var systemImage: String
    var ground: Color
    var ink: Color
    var detailInk: Color
    var action: () -> Void

    @State private var progress: CGFloat = 0
    @State private var ticks = 0
    @State private var committed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let hold: Double = 0.6

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top) {
                Image(systemName: systemImage)
                    .font(.system(size: 28, weight: .semibold))
                Spacer()
                ring
            }
            .padding(.bottom, 8)
            Text(title)
                .font(NightType.display(30, relativeTo: .title))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(detail)
                .font(.subheadline)
                .foregroundStyle(detailInk)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 10)
            NightChip(text: minutes, ground: ink, ink: ground)
        }
        .foregroundStyle(ink)
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 168, alignment: .topLeading)
        .background(ground, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.black.opacity(0.10))
                .frame(height: 5)
                .mask(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .allowsHitTesting(false)
        }
        .scaleEffect(progress > 0 ? 0.97 : 1)
        .shadow(color: .black.opacity(0.4), radius: 15, y: 14)
        .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .onLongPressGesture(minimumDuration: hold, maximumDistance: 30) {
            commit()
        } onPressingChanged: { pressing in
            if pressing {
                ticks += 1
                withAnimation(.linear(duration: hold)) { progress = 1 }
            } else if !committed {
                withAnimation(.easeOut(duration: 0.2)) { progress = 0 }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: ticks)
        .sensoryFeedback(.impact(weight: .heavy), trigger: committed) { _, new in new }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title). \(detail). \(minutes).")
        .accessibilityHint(Copy.holdToLift)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { commit() }
    }

    private var ring: some View {
        ZStack {
            Circle().stroke(ink.opacity(0.15), lineWidth: 4)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(ink, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 28, height: 28)
        .accessibilityHidden(true)
    }

    private func commit() {
        guard !committed else { return }
        committed = true
        progress = 1
        Feedback.play(.punch)
        action()
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            committed = false
            progress = 0
        }
    }
}

/// A U-turn arrow in the system's symbol set.
enum NightSymbol {
    static let uTurn = "arrow.uturn.backward"
}
