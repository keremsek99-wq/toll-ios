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
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    Kicker(text: Copy.stepOneOfTwo, color: Theme.muted)
                    Text(Copy.sourceTitle)
                        .font(Fonts.display(26, relativeTo: .title2))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 10)
                    ForEach(HeardFrom.allCases, id: \.rawValue) { source in
                        Button { onPick(source) } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(source.label)
                                    .font(Fonts.display(38, relativeTo: .largeTitle))
                                    .foregroundStyle(Theme.text)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.5)
                                    .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                                Rectangle()
                                    .fill(Theme.text.opacity(0.25))
                                    .frame(height: 3)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    Text(Copy.sourceBody)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                        .padding(.top, 12)
                    Button(Copy.skip) { onPick(nil) }
                        .font(.body.weight(.medium))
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
        SplitScreen {
            VStack(alignment: .leading, spacing: 0) {
                Kicker(text: Copy.stepTwoOfTwo)
                Text(Copy.hoursTitle)
                    .font(Fonts.display(26, relativeTo: .title2))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                GiantText(text: Copy.hoursDigits(whole), size: 300)
                    .compact(height: 250)
                    .contentTransition(.numericText(value: hours))
                    .animation(.snappy(duration: 0.2), value: whole)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .bottomTrailing) {
                        ClerkView(mood: ClerkMood.atGate(pages: whole), size: 160)
                            .offset(x: 50, y: 6)
                    }
                Text(Copy.hoursUnit(whole))
                    .font(Fonts.display(38, relativeTo: .title))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 22)
        } sheet: {
            dayBar
            Slider(value: $hours, in: 1...8, step: 1)
                .tint(Theme.ground)
                .background {
                    Capsule()
                        .fill(Theme.surface.opacity(0.22))
                        .frame(height: 4)
                }
                .accessibilityLabel(Copy.hoursSliderLabel)
                .accessibilityValue(Copy.hoursValue(whole))
                .accessibilityIdentifier("onboarding-hours-dial")
            Spacer(minLength: 12)
            Button(Copy.continueTitle) { onPick(whole) }
                .buttonStyle(SunButton())
        }
        .sensoryFeedback(.selection, trigger: whole)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("onboarding-hours")
    }

    /// Twenty-four cells, one per hour of the day.
    private var dayBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 3) {
                ForEach(0..<24, id: \.self) { cell in
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(cell < whole ? Theme.accent : Theme.surface.opacity(0.2))
                        .frame(height: 28)
                }
            }
            .animation(.snappy(duration: 0.2), value: whole)
            Text(Copy.hoursDayCaption + ". " + Copy.hoursBody)
                .font(.footnote)
                .foregroundStyle(Theme.mutedOnDark)
                .fixedSize(horizontal: false, vertical: true)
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
        PaperScreen {
            VStack(alignment: .leading, spacing: 10) {
                Kicker(text: Copy.numberKicker(hours: hours), color: Theme.text)
                    .padding(.top, 8)
                GiantText(text: "\(shownDays)", size: 250, color: Theme.text)
                    .compact(height: 200)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentTransition(.numericText(value: Double(shownDays)))
                Text(Copy.numberDaysLine)
                    .font(Fonts.display(30, relativeTo: .title2))
                    .fixedSize(horizontal: false, vertical: true)
                YearDots(marked: shownDays, empty: Theme.text.opacity(0.16))
                    .padding(.top, 8)
                Text(Copy.numberDotsNote)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                Spacer(minLength: 8)
                Button(Copy.numberCTA, action: onTry)
                    .buttonStyle(InkButton())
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
