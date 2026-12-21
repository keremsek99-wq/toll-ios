import DeviceActivity
import SwiftUI
import TollKit

/// The measured figure, right after Screen Time is allowed. The number is drawn by the
/// report extension; the app shows that view and never receives the value.
struct RealFigureView: View {
    @EnvironmentObject private var model: AppModel
    @State private var filter = RealFigureView.lastWeek()

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 16) {
                Text(Copy.realTitle)
                    .font(Typo.title)
                if let hours = model.scrollHours {
                    Text(Copy.realGuess(hours: hours))
                        .foregroundStyle(Theme.muted)
                }
                DeviceActivityReport(DeviceActivityReport.Context(TollConfig.yearFigureContext), filter: filter)
                    .frame(height: 230)
                    .padding(.top, 8)
                Text(Copy.realNote)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Button(Copy.continueTitle) { model.setStage("pick") }
                    .buttonStyle(SignalButton())
            }
            .padding(24)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("onboarding-real")
        }
    }

    private static func lastWeek() -> DeviceActivityFilter {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let start = calendar.date(byAdding: .day, value: -TollConfig.yearFigureDays, to: today) ?? today
        return DeviceActivityFilter(
            segment: .daily(during: DateInterval(start: start, end: today)),
            users: .all,
            devices: .init([.iPhone])
        )
    }
}
