import SwiftUI
import TollKit

struct PaywallView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore
    @State private var showPrivacy = false
    @State private var showTerms = false

    var body: some View {
        PaywallScreen(
            yearly: subscriptions.priceText,
            monthly: subscriptions.monthlyText,
            introEligible: subscriptions.introEligible,
            productMissing: subscriptions.product == nil,
            message: subscriptions.message,
            onStart: buy,
            onNotNow: { model.notNow(entitled: subscriptions.isEntitled) },
            onRestore: {
                Task {
                    await subscriptions.restore()
                    model.noteRestored(subscriptions)
                }
            },
            onTerms: { showTerms = true },
            onPrivacy: { showPrivacy = true }
        )
        .sheet(isPresented: $showPrivacy) {
            NavigationStack { ProseView(title: Copy.privacyTitle, text: Copy.privacyBody) }
        }
        .sheet(isPresented: $showTerms) {
            NavigationStack { ProseView(title: Copy.termsTitle, text: Copy.termsBody(price: subscriptions.priceText)) }
        }
    }

    private func buy() {
        Task {
            let ok = await subscriptions.purchase()
            if ok { model.purchaseSucceeded(subscriptions) }
        }
    }
}
