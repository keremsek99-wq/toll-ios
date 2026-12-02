import SwiftUI
import TollKit

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text(Copy.appName)
                        .font(.system(size: 44, weight: .regular, design: .serif))
                    status
                    if let pending = model.snapshot.pending {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(Copy.waitingKicker)
                                .font(.caption.monospaced())
                                .foregroundStyle(Theme.signal)
                            TokenLabel(token: pending.token, fallback: pending.displayName)
                            NavigationLink(value: Route.toll) {
                                Text(Copy.payInToll)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(SignalButton())
                        }
                    }
                    ForEach(activePasses) { pass in
                        VStack(alignment: .leading, spacing: 6) {
                            Text("\(Copy.openUntilPrefix) \(pass.endsAt.formatted(date: .omitted, time: .shortened))")
                                .font(.headline)
                            TokenLabel(token: pass.token, fallback: pass.displayName)
                            Text(Copy.goToIt)
                                .foregroundStyle(Theme.muted)
                        }
                    }
                    Text(Copy.nextReading(pages: model.snapshot.pagesRequired))
                    Text(Copy.spokenBlurb)
                        .foregroundStyle(Theme.muted)
                    if let banner = model.banner {
                        Text(banner).foregroundStyle(Theme.signal)
                    }
                    NavigationLink(value: Route.ledger) {
                        Text(Copy.ledger).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(QuietButton())
                    NavigationLink(value: Route.settings) {
                        Text(Copy.rules).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(QuietButton())
                }
                .padding(24)
            }
        }
        .navigationBarHidden(true)
    }

    @ViewBuilder
    private var status: some View {
        if model.snapshot.shieldsLive {
            Text(Copy.homeGateUp).font(.title3)
        } else if model.snapshot.selectionData == nil {
            Text(Copy.homeNeedPick).font(.title3)
            if !model.authApproved {
                Text(Copy.homeNeedScreenTime).foregroundStyle(Theme.muted)
            }
        } else {
            Text(Copy.homeGateBuilt).font(.title3)
            Text(Copy.homeGateBuiltBody).foregroundStyle(Theme.muted)
            Button(subscriptions.introEligible ? Copy.startTrial : Copy.subscribe(price: subscriptions.priceText)) {
                model.setStage("paywall")
            }
            .buttonStyle(SignalButton())
        }
    }

    private var activePasses: [PassRecord] {
        model.snapshot.passes.filter { $0.endsAt > Date() }
    }
}
