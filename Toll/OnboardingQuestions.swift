import SwiftUI
import TollKit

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

struct SourceView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(Copy.sourceTitle)
                        .font(.system(.largeTitle, design: .serif))
                    Text(Copy.sourceBody)
                        .foregroundStyle(Theme.muted)
                        .padding(.bottom, 8)
                    ForEach(HeardFrom.allCases, id: \.rawValue) { source in
                        AnswerButton(title: source.label) { model.answerHeardFrom(source) }
                    }
                    Button(Copy.skip) { model.answerHeardFrom(nil) }
                        .buttonStyle(.plain)
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .padding(24)
            }
        }
    }
}

struct HoursView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(Copy.hoursTitle)
                        .font(.system(.largeTitle, design: .serif))
                    Text(Copy.hoursBody)
                        .foregroundStyle(Theme.muted)
                        .padding(.bottom, 8)
                    ForEach(ScrollBand.allCases, id: \.rawValue) { band in
                        AnswerButton(title: band.label) { model.answerBand(band) }
                    }
                }
                .padding(24)
            }
        }
    }
}

struct NumberView: View {
    @EnvironmentObject private var model: AppModel

    private var hours: Int { model.scrollBand?.hoursPerDay ?? 0 }
    private var days: Int { OnboardingMath.daysPerYear(hoursPerDay: hours) }

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 16) {
                Spacer()
                Text(Copy.numberKicker(hours: hours))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.signal)
                    .textCase(.uppercase)
                    .tracking(1.1)
                Text(Copy.numberDays(days))
                    .font(.system(size: 72, weight: .regular, design: .serif))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(Copy.numberLine)
                    .font(.title3)
                yearBar
                Text(Copy.numberNote)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Button(Copy.numberCTA) { model.startDemo() }
                    .buttonStyle(SignalButton())
                Button(Copy.skipDemo) { model.finishDemo(completed: false) }
                    .buttonStyle(QuietButton())
            }
            .padding(24)
        }
    }

    private var yearBar: some View {
        let fraction = OnboardingMath.yearFraction(hoursPerDay: hours)
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.line)
                Capsule().fill(Theme.signal).frame(width: geo.size.width * fraction)
            }
        }
        .frame(height: 10)
        .accessibilityLabel(Copy.numberBarLabel(days: days))
    }
}

/// One page of the reading toll before any permission or purchase. Opens nothing.
struct DemoCrossingView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        ReadingView(demo: true) { completed in
            model.finishDemo(completed: completed)
        }
    }
}
