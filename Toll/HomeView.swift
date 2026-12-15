import StoreKit
import SwiftUI
import TollKit

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore
    @Environment(\.requestReview) private var requestReview
    @AppStorage("toll.review.asked") private var reviewAsked = false

    var body: some View {
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .center, spacing: 12) {
                        ClerkView(mood: ClerkMood.atHome(pages: model.snapshot.pagesRequired), size: 72)
                        Text(Copy.appName)
                            .font(Typo.title)
                    }
                    status
                    if let pending = model.snapshot.pending {
                        SlipSurface {
                            VStack(alignment: .leading, spacing: 10) {
                                Kicker(text: Copy.waitingKicker)
                                TokenLabel(token: pending.token, fallback: pending.displayName)
                                NavigationLink(value: Route.toll) {
                                    Text(Copy.payInToll)
                                }
                                .buttonStyle(InkButton())
                            }
                        }
                    }
                    ForEach(activePasses) { pass in
                        SlipSurface {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("\(Copy.openUntilPrefix) \(pass.endsAt.formatted(date: .omitted, time: .shortened))")
                                    .font(.headline)
                                TokenLabel(token: pass.token, fallback: pass.displayName)
                                Text(Copy.goToIt)
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.muted)
                            }
                        }
                    }
                    today
                    SlipSurface {
                        VStack(alignment: .leading, spacing: 12) {
                            ReceiptRow(
                                label: Copy.receiptNextToll,
                                value: Copy.pagesShort(max(1, model.snapshot.pagesRequired))
                            )
                            LadderView(current: max(1, model.snapshot.pagesRequired))
                            Text(Copy.spokenBlurb)
                                .font(.subheadline)
                                .foregroundStyle(Theme.muted)
                        }
                    }
                    if let line = keptToday {
                        VStack(alignment: .leading, spacing: 6) {
                            Kicker(text: Copy.keptToday)
                            Text(line)
                                .font(Typo.quote)
                        }
                    }
                    if let banner = model.banner {
                        Text(banner)
                            .font(.body.weight(.medium))
                    }
                    VStack(spacing: 10) {
                        NavigationLink(value: Route.ledger) {
                            homeLink(Copy.ledger, systemImage: "list.bullet.rectangle")
                        }
                        NavigationLink(value: Route.settings) {
                            homeLink(Copy.rules, systemImage: "slider.horizontal.3")
                        }
                    }
                }
                .padding(24)
            }
        }
        .navigationBarHidden(true)
        .task { askForReviewIfEarned() }
    }

    /// One request, after a week of use and five turn-backs. Never with a toll waiting.
    private func askForReviewIfEarned() {
        let events = model.snapshot.events
        let earned = ReviewMath.shouldAsk(
            firstEventAt: events.first?.at,
            now: Date(),
            turnedBack: events.filter { $0.kind == "turnedBack" }.count,
            alreadyAsked: reviewAsked,
            hasPending: model.snapshot.pending != nil
        )
        guard earned else { return }
        reviewAsked = true
        requestReview()
    }

    private var today: some View {
        VStack(alignment: .leading, spacing: 10) {
            Kicker(text: Copy.today)
            HStack(spacing: 8) {
                StatTile(value: "\(todayTurnedBack.count)", label: Copy.statTurnedBack, inked: true)
                StatTile(value: "\(todayPaid.count)", label: Copy.statCrossings)
                StatTile(value: "\(todayMinutes)", label: Copy.statMinutesBought)
            }
            DayStrip(
                paid: todayPaid.map { event in
                    DayStrip.Mark(id: event.id, start: dayFraction(event.at), width: Double(event.minutes ?? 0) / 1440)
                },
                turnedBack: todayTurnedBack.map { event in
                    DayStrip.Mark(id: event.id, start: dayFraction(event.at), width: 0)
                }
            )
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

    private func dayFraction(_ date: Date) -> Double {
        let start = Calendar.current.startOfDay(for: date)
        return min(1, max(0, date.timeIntervalSince(start) / 86_400))
    }

    private func homeLink(_ title: String, systemImage: String) -> some View {
        HStack {
            Image(systemName: systemImage)
                .frame(width: 24)
            Text(title)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.muted)
        }
        .foregroundStyle(Theme.text)
        .padding(16)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
    }

    @ViewBuilder
    private var status: some View {
        if model.snapshot.shieldsLive {
            Label(Copy.homeGateUp, systemImage: "lock")
                .font(.title3.weight(.medium))
        } else if model.snapshot.selectionData == nil {
            SlipSurface {
                VStack(alignment: .leading, spacing: 8) {
                    Text(Copy.homeNeedPick).font(.title3)
                    if !model.authApproved {
                        Text(Copy.homeNeedScreenTime).foregroundStyle(Theme.muted)
                    }
                }
            }
        } else {
            SlipSurface {
                VStack(alignment: .leading, spacing: 12) {
                    Text(Copy.homeGateBuilt).font(.title3)
                    Text(Copy.homeGateBuiltBody).foregroundStyle(Theme.muted)
                    Button(subscriptions.introEligible ? Copy.startTrial : Copy.subscribe(price: subscriptions.priceText)) {
                        model.setStage("paywall")
                    }
                    .buttonStyle(InkButton())
                }
            }
        }
    }

    private var activePasses: [PassRecord] {
        model.snapshot.passes.filter { $0.endsAt > Date() }
    }
}
