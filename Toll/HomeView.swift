import StoreKit
import SwiftUI
import TollKit

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore

    var body: some View {
        NightScreen(lamp: UnitPoint(x: 0.25, y: 0.02)) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    boothRow
                    VStack(alignment: .leading, spacing: 4) {
                        Text(todayPaid.isEmpty ? Copy.quietShift : Copy.busyShift)
                            .font(NightType.display(30, relativeTo: .largeTitle))
                        Text(shiftLine)
                            .font(.subheadline)
                            .foregroundStyle(Night.mute)
                        if model.snapshot.shieldsLive {
                            Label(Copy.homeGateUp, systemImage: "lock.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Night.amber)
                                .padding(.top, 4)
                        }
                    }
                    setupCards
                    boothLog
                    if let line = keptToday {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(Copy.keptToday.uppercased())
                                    .font(.caption.weight(.bold))
                                    .tracking(1.2)
                                    .foregroundStyle(Night.mute)
                                Text(line)
                                    .font(NightType.quote(19))
                            }
                        }
                    }
                    weekCard
                    if let banner = model.banner {
                        Text(banner)
                            .font(.body.weight(.medium))
                    }
                    HStack(spacing: 10) {
                        NavigationLink(value: Route.ledger) { Text(Copy.ledger) }
                        NavigationLink(value: Route.settings) { Text(Copy.rules) }
                    }
                    .buttonStyle(GlassButton())
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
        }
        .navigationBarHidden(true)
    }

    /// The booth with the clerk on duty, and the U-turn counter on an LED sign beside it.
    private var boothRow: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: -4) {
                BoothRoof(height: 20)
                BoothWindow(mood: mood, height: 150, fill: 0.84)
            }
            .frame(width: 140)
            LEDPanel {
                VStack(alignment: .leading, spacing: 0) {
                    LEDText(text: Copy.ledUTurns, size: 14, color: Night.mute, fixed: true)
                    LEDText(text: Copy.ledToday, size: 14, color: Night.mute, fixed: true)
                    LEDText(text: "\(todayTurnedBack.count)", size: 92, color: Night.green, fixed: true)
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
            .frame(height: 164)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(todayTurnedBack.count) \(Copy.statTurnedBack)")
        }
    }

    private var mood: ClerkMood {
        if todayEvents.isEmpty { return .dozing }
        return ClerkMood.atHome(pages: model.snapshot.pagesRequired)
    }

    private var shiftLine: String {
        let next = Copy.receiptNextToll + ": " + Copy.pagesShort(pages) + "."
        guard let last = todayPaid.map(\.at).max() else { return Copy.noCrossingsYet + " " + next }
        return Copy.lastCrossing(last.formatted(date: .omitted, time: .shortened)) + " " + next
    }

    private var boothLog: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text(Copy.boothLog)
                    Spacer()
                    Text(Copy.minutesSold(todayMinutes))
                }
                .font(.caption.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(Night.mute)
                .padding(.bottom, 6)
                if todayLog.isEmpty {
                    Text(Copy.noCrossingsYet)
                        .font(.subheadline)
                        .foregroundStyle(Night.mute)
                        .padding(.vertical, 8)
                }
                ForEach(Array(todayLog.enumerated()), id: \.element.id) { index, event in
                    HStack(spacing: 12) {
                        Text(event.at.formatted(date: .omitted, time: .shortened))
                            .font(NightType.mono(12))
                            .foregroundStyle(Night.mute)
                            .lineLimit(1)
                            .fixedSize()
                        TokenLabel(token: event.token, fallback: event.appName ?? Copy.anApp)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                        Spacer(minLength: 6)
                        if event.kind == "turnedBack" {
                            NightChip(text: Copy.chipUTurn, ground: Night.green, ink: Night.ground, systemImage: NightSymbol.uTurn)
                        } else {
                            NightChip(text: event.summary, ground: Night.amber.opacity(0.18), ink: Night.amber)
                        }
                    }
                    .padding(.vertical, 9)
                    .overlay(alignment: .top) {
                        if index > 0 { Rectangle().fill(.white.opacity(0.08)).frame(height: 1) }
                    }
                }
            }
        }
    }

    private var weekCard: some View {
        NavigationLink(value: Route.week) {
            GlassCard {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(Copy.thisWeekCaps)
                            .foregroundStyle(Night.mute)
                        Spacer()
                        Text(Copy.nightsWithUTurn(weekLights.filter { $0.on }.count))
                            .foregroundStyle(Night.green)
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Night.mute)
                    }
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    HStack {
                        ForEach(Array(weekLights.enumerated()), id: \.offset) { _, light in
                            VStack(spacing: 5) {
                                Circle()
                                    .fill(light.on ? Night.green : Color.white.opacity(0.10))
                                    .frame(width: 28, height: 28)
                                    .shadow(color: light.on ? Night.green.opacity(0.8) : .clear, radius: 8)
                                Text(light.letter)
                                    .font(.caption2)
                                    .foregroundStyle(Night.mute)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Copy.weekOpen)
        .accessibilityIdentifier("home-week")
    }

    private var weekLights: [(letter: String, on: Bool)] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.setLocalizedDateFormatFromTemplate("EEEEE")
        return (0..<7).map { offset in
            let day = calendar.date(byAdding: .day, value: offset, to: start) ?? start
            let on = model.snapshot.events.contains { $0.kind == "turnedBack" && calendar.isDate($0.at, inSameDayAs: day) }
            return (formatter.string(from: day), on)
        }
    }

    private var todayLog: [LedgerEvent] {
        todayEvents.filter { $0.kind == "paid" || $0.kind == "turnedBack" }.sorted { $0.at < $1.at }
    }

    private var pages: Int { max(1, model.snapshot.pagesRequired) }

    /// Things that need an action, on the light ground above the sheet.
    @ViewBuilder
    private var setupCards: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !model.snapshot.shieldsLive {
                status
            }
            if let pending = model.snapshot.pending {
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(Copy.waitingKicker)
                            .font(NightType.mono(12))
                            .foregroundStyle(Night.amber)
                        TokenLabel(token: pending.token, fallback: pending.displayName)
                            .font(.headline)
                        NavigationLink(value: Route.toll) {
                            Text(Copy.payInToll)
                        }
                        .buttonStyle(SignalRedButton())
                    }
                }
            }
            ForEach(activePasses) { pass in
                GlassCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(Copy.openUntilPrefix) \(pass.endsAt.formatted(date: .omitted, time: .shortened))")
                            .font(.headline)
                            .foregroundStyle(Night.green)
                        TokenLabel(token: pass.token, fallback: pass.displayName)
                        Text(Copy.goToIt)
                            .font(.subheadline)
                            .foregroundStyle(Night.mute)
                    }
                }
            }
        }

    }

    private var todayEvents: [LedgerEvent] {
        model.snapshot.events.filter { Calendar.current.isDateInToday($0.at) }
    }

    private var todayPaid: [LedgerEvent] { todayEvents.filter { $0.kind == "paid" } }

    private var todayTurnedBack: [LedgerEvent] { todayEvents.filter { $0.kind == "turnedBack" } }

    private var todayMinutes: Int {
        todayPaid.reduce(0) { $0 + ($1.minutes ?? 0) }
    }

    private var keptToday: String? {
        model.snapshot.keptLines.last(where: { Calendar.current.isDateInToday($0.at) })?.text
    }

    @ViewBuilder
    private var status: some View {
        if model.snapshot.selectionData == nil {
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text(Copy.homeNeedPick).font(.title3.weight(.semibold))
                    if !model.authApproved {
                        Text(Copy.homeNeedScreenTime).foregroundStyle(Night.mute)
                    }
                }
            }
        } else {
            GlassCard {
                VStack(alignment: .leading, spacing: 12) {
                    Text(Copy.homeGateBuilt).font(.title3.weight(.semibold))
                    Text(Copy.homeGateBuiltBody).foregroundStyle(Night.mute)
                    Button(subscriptions.introEligible ? Copy.startTrial : Copy.subscribe(price: subscriptions.priceText)) {
                        model.setStage("paywall")
                    }
                    .buttonStyle(SignalRedButton())
                }
            }
        }
    }

    private var activePasses: [PassRecord] {
        model.snapshot.passes.filter { $0.endsAt > Date() }
    }
}
