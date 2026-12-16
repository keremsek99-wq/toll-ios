import SwiftUI
import TollKit

struct PaywallView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore
    @State private var showPrivacy = false
    @State private var showTerms = false

    var body: some View {
        PaywallScreen(
            selection: $subscriptions.selectedPlan,
            content: subscriptions.paywallContent(notificationsAllowed: model.snapshot.notificationsAllowed),
            purchasing: subscriptions.isPurchasing,
            onStart: buy,
            onClose: close,
            onRestore: {
                model.recordStep("restore_tapped")
                Task {
                    await subscriptions.restore()
                    model.noteRestored(subscriptions)
                }
            },
            onTerms: { showTerms = true },
            onPrivacy: { showPrivacy = true },
            onRetry: { Task { await subscriptions.refresh() } },
            headline: personalHeadline,
            days: model.scrollHours.map { OnboardingMath.daysPerYear(hoursPerDay: $0) }
        )
        .onChange(of: subscriptions.selectedPlan) { _, plan in
            model.recordStep(plan == .annual ? "plan_selected_annual" : "plan_selected_\(subscriptions.shortPlanName)")
        }
        .sheet(isPresented: $showPrivacy) {
            NavigationStack { ProseView(title: Copy.privacyTitle, text: Copy.privacyBody) }
        }
        .sheet(isPresented: $showTerms) {
            NavigationStack { ProseView(title: Copy.termsTitle, text: Copy.termsBody(price: subscriptions.priceText)) }
        }
    }

    private var personalHeadline: String? {
        guard let hours = model.scrollHours else { return nil }
        return Copy.paywallTitlePersonal(days: OnboardingMath.daysPerYear(hoursPerDay: hours))
    }

    private func buy() {
        let plan = subscriptions.selectedPlan == .annual ? "annual" : subscriptions.shortPlanName
        let trial = subscriptions.selectedPlan == .annual && subscriptions.introEligible
        model.recordStep("cta_tapped_\(plan)_\(trial ? "trial" : "paid")")
        Task {
            let ok = await subscriptions.purchase()
            if ok {
                model.recordStep("purchase_ok_\(plan)_\(trial ? "trial" : "paid")")
                model.purchaseSucceeded(subscriptions)
            }
        }
    }

    private func close() {
        model.recordStep("paywall_closed")
        model.notNow(entitled: subscriptions.isEntitled)
    }
}
