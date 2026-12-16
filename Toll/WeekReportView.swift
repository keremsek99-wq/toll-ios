import StoreKit
import SwiftUI
import TollKit

/// The weekly figure. The only place Toll asks the system for a rating, and only when ReviewMath allows it.
struct WeekReportView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.requestReview) private var requestReview
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage("toll.review.version") private var askedVersion = ""

    var body: some View {
        DarkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Kicker(text: Copy.weekOpen, color: Theme.mutedOnDark)
                    HStack(alignment: .lastTextBaseline, spacing: 14) {
                        GiantText(text: "\(turnedBack)", size: 230, color: Theme.ground)
                            .compact(height: 190)
                        Text(Copy.weekBig)
                            .font(Fonts.display(30, relativeTo: .title))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(turnedBack) \(Copy.statTurnedBack)")
                    if weekEvents.isEmpty {
                        Text(Copy.weekEmpty)
                            .foregroundStyle(Theme.mutedOnDark)
                    }
                    days
                    VStack(spacing: 0) {
                        SheetRow(label: Copy.weekCrossings, value: "\(crossings)")
                        SheetRow(label: Copy.weekMinutes, value: "\(minutes)")
                        SheetRow(label: Copy.weekKept, value: "\(kept)")
                    }
                }
                .padding(24)
            }
        }
        .navigationTitle(Copy.weekOpen)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Theme.text, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar { ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1).accessibilityHidden(true) } }
        .accessibilityIdentifier("screen-week")
        .task { await askIfEarned() }
    }

    private var days: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(Copy.weekDays)
                    .font(Fonts.medium(16))
                    .foregroundStyle(Theme.mutedOnDark)
                Spacer()
                Text(Copy.weekDaysOf(daysWithTurnBack.filter { $0 }.count))
                    .font(Fonts.strong(16))
            }
            HStack(spacing: 6) {
                ForEach(Array(daysWithTurnBack.enumerated()), id: \.offset) { _, hit in
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(hit ? Theme.ground : Theme.surface.opacity(0.18))
                        .frame(height: typeSize.isAccessibilitySize ? 22 : 30)
                }
            }
            .accessibilityHidden(true)
        }
    }

    private var weekStart: Date {
        Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
    }

    private var weekEvents: [LedgerEvent] {
        model.snapshot.events.filter { $0.at >= weekStart }
    }

    private var turnedBack: Int { weekEvents.filter { $0.kind == "turnedBack" }.count }
    private var crossings: Int { weekEvents.filter { $0.kind == "paid" }.count }
    private var minutes: Int { weekEvents.filter { $0.kind == "paid" }.reduce(0) { $0 + ($1.minutes ?? 0) } }
    private var kept: Int { model.snapshot.keptLines.filter { $0.at >= weekStart }.count }

    private var daysWithTurnBack: [Bool] {
        let calendar = Calendar.current
        return (0..<7).map { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: weekStart) else { return false }
            return weekEvents.contains { $0.kind == "turnedBack" && calendar.isDate($0.at, inSameDayAs: day) }
        }
    }

    private func askIfEarned() async {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let earned = ReviewMath.shouldAskAtWeekReport(
            firstEventAt: model.snapshot.events.first?.at,
            now: Date(),
            weekTurnedBack: turnedBack,
            askedVersion: askedVersion,
            version: version,
            hasPending: model.snapshot.pending != nil,
            emergencyActive: (model.snapshot.emergencyUntil ?? .distantPast) > Date()
        )
        guard earned else { return }
        // Let the figure land before the system sheet covers it.
        try? await Task.sleep(for: .seconds(2))
        guard !Task.isCancelled else { return }
        askedVersion = version
        requestReview()
    }
}
