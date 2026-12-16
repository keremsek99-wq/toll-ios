import StoreKit
import SwiftUI
import TollKit

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore
    @Environment(\.requestReview) private var requestReview
    @AppStorage("toll.review.asked") private var reviewAsked = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        GeometryReader { geo in
            ZStack {
                VStack(spacing: 0) {
                    Theme.ground
                    Theme.text
                }
                .ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 0) {
                            hero
                            setupCards
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.ground)
                        DarkSheet { sheetContent }
                            .background(Theme.ground)
                    }
                    .frame(minHeight: geo.size.height, alignment: .top)
                }
            }
        }
        .foregroundStyle(Theme.text)
        .tint(Theme.text)
        .preferredColorScheme(.light)
        .navigationBarHidden(true)
        .task { askForReviewIfEarned() }
    }

    private var pages: Int { max(1, model.snapshot.pagesRequired) }

    /// The next toll as one number, with the clerk leaning in from the edge.
    private var hero: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(text: Copy.homeNextToll)
                .padding(.top, 12)
            GiantText(text: "\(pages)", size: 340)
                .compact(height: 290)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottomTrailing) {
                    ClerkView(mood: ClerkMood.atHome(pages: model.snapshot.pagesRequired), size: 180)
                        .offset(x: 58, y: 10)
                }
            Text(Copy.homePagesToCross(pages))
                .font(Fonts.display(38, relativeTo: .title))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 22)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Copy.receiptNextToll + ": " + Copy.pagesShort(pages))
    }

    /// Things that need an action, on the light ground above the sheet.
    @ViewBuilder
    private var setupCards: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !model.snapshot.shieldsLive {
                status
            }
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
        }
        .padding(.horizontal, 24)
        .padding(.bottom, model.snapshot.pending != nil || !activePasses.isEmpty || !model.snapshot.shieldsLive ? 20 : 0)
    }

    @ViewBuilder
    private var sheetContent: some View {
        if model.snapshot.shieldsLive {
            Label(Copy.homeGateUp, systemImage: "lock")
                .font(.body.weight(.medium))
                .foregroundStyle(Theme.mutedOnDark)
        }
        Kicker(text: Copy.today, color: Theme.mutedOnDark)
        todayStats
        if let line = keptToday {
            VStack(alignment: .leading, spacing: 4) {
                Kicker(text: Copy.keptToday, color: Theme.mutedOnDark)
                Text(line)
                    .font(Typo.quote)
            }
        }
        if let banner = model.banner {
            Text(banner)
                .font(.body.weight(.medium))
        }
        Spacer(minLength: 8)
        HStack(spacing: 10) {
            NavigationLink(value: Route.ledger) { Text(Copy.ledger) }
            NavigationLink(value: Route.settings) { Text(Copy.rules) }
        }
        .buttonStyle(GhostButton())
    }

    @ViewBuilder
    private var todayStats: some View {
        let stats = Group {
            SheetStat(value: "\(todayTurnedBack.count)", label: Copy.statTurnedBack)
            SheetStat(value: "\(todayPaid.count)", label: Copy.statCrossings)
            SheetStat(value: "\(todayMinutes)", label: Copy.statMinutesBought)
        }
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 8) { stats }
        } else {
            HStack(alignment: .top, spacing: 12) { stats }
        }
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
