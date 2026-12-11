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
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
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
    var onPick: (ScrollBand) -> Void

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(Copy.hoursTitle)
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    Text(Copy.hoursBody)
                        .foregroundStyle(Theme.muted)
                        .padding(.bottom, 8)
                    ForEach(ScrollBand.allCases, id: \.rawValue) { band in
                        AnswerButton(title: band.label) { onPick(band) }
                    }
                }
                .padding(24)
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("onboarding-hours")
        }
    }
}

struct NumberScreen: View {
    var hours: Int
    var onTry: () -> Void
    var onSkip: () -> Void

    private var days: Int { OnboardingMath.daysPerYear(hoursPerDay: hours) }

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 16) {
                Spacer()
                ClerkView(mood: .sigh, size: 120)
                Text(Copy.numberKicker(hours: hours))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.accentText)
                    .textCase(.uppercase)
                    .tracking(1.1)
                Text(Copy.numberDays(days))
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(Copy.numberLine)
                    .font(.title3)
                yearBar
                Text(Copy.numberNote)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Button(Copy.numberCTA, action: onTry)
                    .buttonStyle(SignalButton())
                Button(Copy.skipDemo, action: onSkip)
                    .buttonStyle(QuietButton())
            }
            .padding(24)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("onboarding-number")
        }
    }

    private var yearBar: some View {
        let fraction = OnboardingMath.yearFraction(hoursPerDay: hours)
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
