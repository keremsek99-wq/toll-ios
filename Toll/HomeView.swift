import SwiftUI
import TollKit

struct HomeView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .center, spacing: 14) {
                        ClerkView(mood: ClerkMood.atHome(pages: model.snapshot.pagesRequired), size: 76)
                        Text(Copy.appName)
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                    }
                    status
                    if let pending = model.snapshot.pending {
                        Surface {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(Copy.waitingKicker)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(Theme.accentText)
                                    .textCase(.uppercase)
                                    .tracking(1)
                                TokenLabel(token: pending.token, fallback: pending.displayName)
                                NavigationLink(value: Route.toll) {
                                    Text(Copy.payInToll)
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(SignalButton())
                            }
                        }
                    }
                    ForEach(activePasses) { pass in
                        Surface {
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
                    Surface {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(Copy.nextReading(pages: model.snapshot.pagesRequired), systemImage: "book.closed")
                            Text(Copy.spokenBlurb)
                                .font(.subheadline)
                                .foregroundStyle(Theme.muted)
                        }
                    }
                    if let banner = model.banner {
                        Text(banner).foregroundStyle(Theme.accentText)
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
    }

    private func homeLink(_ title: String, systemImage: String) -> some View {
        HStack {
            Image(systemName: systemImage)
                .foregroundStyle(Theme.accentText)
                .frame(width: 24)
            Text(title)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.muted)
        }
        .padding(16)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @ViewBuilder
    private var status: some View {
        if model.snapshot.shieldsLive {
            Surface {
                Label(Copy.homeGateUp, systemImage: "lock")
                    .font(.title3)
            }
        } else if model.snapshot.selectionData == nil {
            Surface {
                VStack(alignment: .leading, spacing: 8) {
                    Text(Copy.homeNeedPick).font(.title3)
                    if !model.authApproved {
                        Text(Copy.homeNeedScreenTime).foregroundStyle(Theme.muted)
                    }
                }
            }
        } else {
            Surface {
                VStack(alignment: .leading, spacing: 12) {
                    Text(Copy.homeGateBuilt).font(.title3)
                    Text(Copy.homeGateBuiltBody).foregroundStyle(Theme.muted)
                    Button(subscriptions.introEligible ? Copy.startTrial : Copy.subscribe(price: subscriptions.priceText)) {
                        model.setStage("paywall")
                    }
                    .buttonStyle(SignalButton())
                }
            }
        }
    }

    private var activePasses: [PassRecord] {
        model.snapshot.passes.filter { $0.endsAt > Date() }
    }
}
