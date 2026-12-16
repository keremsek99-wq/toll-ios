import SwiftUI
import TollKit

// Screens here take plain values and closures, with no app model,
// so the preview target can render them for snapshots.

/// One-tap answer row. Tapping moves on, so there is no separate Continue.
private struct AnswerButton: View {
    var title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(QuietButton())
    }
}

struct SourceScreen: View {
    var onPick: (HeardFrom?) -> Void

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(Copy.sourceTitle)
                        .font(Typo.title)
                    Text(Copy.sourceBody)
                        .foregroundStyle(Theme.muted)
                        .padding(.bottom, 8)
                    ForEach(HeardFrom.allCases, id: \.rawValue) { source in
                        AnswerButton(title: source.label) { onPick(source) }
                    }
                    Button(Copy.skip) { onPick(nil) }
                        .buttonStyle(.plain)
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .padding(24)
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("onboarding-source")
        }
    }
}

struct HoursScreen: View {
    var onPick: (Int) -> Void

    @State private var hours: Double = 3

    private var whole: Int { Int(hours.rounded()) }

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 14) {
                Text(Copy.hoursTitle)
                    .font(Typo.title)
                Text(Copy.hoursBody)
                    .foregroundStyle(Theme.muted)
                Spacer()
                HStack(alignment: .bottom, spacing: 12) {
                    ClerkView(mood: ClerkMood.atGate(pages: whole), size: 110)
                    Text(Copy.hoursValue(whole))
                        .font(Fonts.display(52))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                        .contentTransition(.numericText(value: hours))
                        .animation(.snappy(duration: 0.2), value: whole)
                }
                dayBar
                Slider(value: $hours, in: 1...8, step: 1)
                    .tint(Theme.accent)
                    .accessibilityLabel(Copy.hoursSliderLabel)
                    .accessibilityValue(Copy.hoursValue(whole))
                    .accessibilityIdentifier("onboarding-hours-dial")
                Spacer()
                Button(Copy.continueTitle) { onPick(whole) }
                    .buttonStyle(SignalButton())
            }
            .padding(24)
            .sensoryFeedback(.selection, trigger: whole)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("onboarding-hours")
        }
    }

    /// Twenty-four cells, one per hour of the day.
    private var dayBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 3) {
                ForEach(0..<24, id: \.self) { cell in
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(cell < whole ? Theme.accent : Theme.text.opacity(0.16))
                        .frame(height: 26)
                }
            }
            .animation(.snappy(duration: 0.2), value: whole)
            Text(Copy.hoursDayCaption)
                .font(.footnote)
                .foregroundStyle(Theme.muted)
        }
        .accessibilityHidden(true)
    }
}

struct NumberScreen: View {
    var hours: Int
    var onTry: () -> Void
    var onSkip: () -> Void

    private var days: Int { OnboardingMath.daysPerYear(hoursPerDay: hours) }

    @State private var shownDays = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        DarkScreen {
            VStack(alignment: .leading, spacing: 10) {
                Kicker(text: Copy.numberKicker(hours: hours), color: Theme.ground)
                    .padding(.top, 8)
                GiantText(text: "\(shownDays)", size: 250, color: Theme.ground)
                    .compact(height: 200)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentTransition(.numericText(value: Double(shownDays)))
                Text(Copy.numberDaysLine)
                    .font(Fonts.display(30, relativeTo: .title2))
                    .fixedSize(horizontal: false, vertical: true)
                YearDots(marked: shownDays)
                    .padding(.top, 8)
                Text(Copy.numberDotsNote)
                    .font(.footnote)
                    .foregroundStyle(Theme.mutedOnDark)
                Spacer(minLength: 8)
                Button(Copy.numberCTA, action: onTry)
                    .buttonStyle(SunButton())
                Button(Copy.skipDemo, action: onSkip)
                    .font(.body.weight(.medium))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
            .overlay(alignment: .topTrailing) {
                ClerkView(mood: .frazzled, size: 140)
                    .offset(x: 46, y: -4)
            }
            .onAppear {
                if reduceMotion {
                    shownDays = days
                } else {
                    withAnimation(.easeOut(duration: 0.7)) { shownDays = days }
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("onboarding-number")
        }
    }

    private var yearBar: some View {
        let fraction = days > 0 ? OnboardingMath.yearFraction(hoursPerDay: hours) * Double(shownDays) / Double(days) : 0
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.line)
                Capsule().fill(Theme.accent).frame(width: geo.size.width * fraction)
            }
        }
        .frame(height: 10)
        .accessibilityLabel(Copy.numberBarLabel(days: days))
    }
}
