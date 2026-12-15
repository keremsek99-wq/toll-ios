import DeviceActivity
import SwiftUI
import TollKit

// Runs in a sandbox that can read Screen Time and cannot write or send anything.
// The number is drawn here and never reaches the app.

@main
struct TollReportExtension: DeviceActivityReportExtension {
    var body: some DeviceActivityReportScene {
        YearFigureReport { figure in
            YearFigureView(figure: figure)
        }
    }
}

struct YearFigure {
    var minutesPerDay: Int
    var daysPerYear: Int
}

struct YearFigureReport: DeviceActivityReportScene {
    let context = DeviceActivityReport.Context(TollConfig.yearFigureContext)
    let content: (YearFigure) -> YearFigureView

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> YearFigure {
        var total: TimeInterval = 0
        var daysWithUse = 0
        for await device in data {
            for await segment in device.activitySegments {
                let seconds = segment.totalActivityDuration
                if seconds > 0 {
                    total += seconds
                    daysWithUse += 1
                }
            }
        }
        return YearFigure(
            minutesPerDay: OnboardingMath.minutesPerDay(totalSeconds: total, daysWithUse: daysWithUse),
            daysPerYear: OnboardingMath.daysPerYear(totalSeconds: total, daysWithUse: daysWithUse)
        )
    }
}

struct YearFigureView: View {
    var figure: YearFigure

    private let ground = Color(red: 1.0, green: 0.847, blue: 0.302)
    private let ink = Color(red: 0.106, green: 0.082, blue: 0.188)
    private let muted = Color(red: 0.357, green: 0.329, blue: 0.439)
    private let accentText = Color(red: 0.651, green: 0.106, blue: 0.071)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Copy.realKicker)
                .font(.system(size: 12, weight: .medium))
                .textCase(.uppercase)
                .tracking(1.1)
                .foregroundStyle(accentText)
            if figure.minutesPerDay > 0 {
                Text(Copy.realPerDay(minutes: figure.minutesPerDay))
                    .font(.system(.title3, design: .rounded).weight(.semibold))
                    .foregroundStyle(ink)
                Text(Copy.numberDays(figure.daysPerYear))
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .foregroundStyle(ink)
                Text(Copy.realLine)
                    .font(.title3)
                    .foregroundStyle(ink)
            } else {
                Text(Copy.realEmpty)
                    .font(.title3)
                    .foregroundStyle(muted)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(ground)
    }
}
