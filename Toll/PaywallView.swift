import SwiftUI
import TollKit

struct PaywallView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore
    @State private var showPrivacy = false
    @State private var showTerms = false

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(Copy.paywallKicker)
                        .font(.caption.monospaced())
                        .foregroundStyle(Theme.signal)
                    Text(Copy.paywallTitle)
                        .font(.system(.largeTitle, design: .serif))
                    Text(Copy.paywallSubtitle)
                        .font(.title3)
                        .foregroundStyle(Theme.muted)
                    Text(Copy.paywallGets)
                    row(Copy.paywallToday, Copy.paywallTodayBody)
                    row(Copy.paywallRemind, Copy.paywallRemindBody)
                    row(Copy.paywallCharge, Copy.paywallChargeBody(price: subscriptions.priceText))
                    Text(Copy.yearlyPrice(price: subscriptions.priceText))
                        .font(.title2.weight(.medium))
                    if subscriptions.loadFailed {
                        Text(Copy.productMissing)
                            .foregroundStyle(Theme.muted)
                    }
                    if let message = subscriptions.message {
                        Text(message).foregroundStyle(Theme.signal)
                    }
                    Button(buttonTitle) { buy() }
                        .buttonStyle(SignalButton())
                        .disabled(subscriptions.product == nil)
                    Button(Copy.notNow) { model.notNow(entitled: subscriptions.isEntitled) }
                        .buttonStyle(QuietButton())
                    Text(Copy.trialTerms(price: subscriptions.priceText))
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                    Text(Copy.noCountdown)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                    HStack(spacing: 18) {
                        Button(Copy.restore) {
                            Task {
                                await subscriptions.restore()
                                model.noteRestored(subscriptions)
                            }
                        }
                        Button(Copy.terms) { showTerms = true }
                        Button(Copy.privacy) { showPrivacy = true }
                    }
                    .font(.footnote)
                    .buttonStyle(.plain)
                    .foregroundStyle(Theme.muted)
                }
                .padding(24)
            }
        }
        .sheet(isPresented: $showPrivacy) {
            NavigationStack { ProseView(title: Copy.privacyTitle, text: Copy.privacyBody) }
        }
        .sheet(isPresented: $showTerms) {
            NavigationStack { ProseView(title: Copy.termsTitle, text: Copy.termsBody(price: subscriptions.priceText)) }
        }
    }

    private var buttonTitle: String {
        subscriptions.introEligible ? Copy.startTrial : Copy.subscribe(price: subscriptions.priceText)
    }

    private func buy() {
        Task {
            let ok = await subscriptions.purchase()
            if ok { model.purchaseSucceeded(subscriptions) }
        }
    }

    private func row(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.headline)
            Text(body).foregroundStyle(Theme.muted)
        }
    }
}
