import SwiftUI
import TollKit

struct PaywallScreen: View {
    var yearly: String
    var monthly: String
    var introEligible: Bool
    var productMissing: Bool
    var message: String?
    var onStart: () -> Void
    var onNotNow: () -> Void
    var onRestore: () -> Void
    var onTerms: () -> Void
    var onPrivacy: () -> Void

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    GateMark()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(Copy.paywallKicker)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Theme.signal)
                            .textCase(.uppercase)
                            .tracking(1.1)
                        Text(Copy.paywallTitle)
                            .font(.system(size: 40, weight: .regular, design: .serif))
                        Text(Copy.paywallSubtitle)
                            .font(.title3)
                            .foregroundStyle(Theme.muted)
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        Text(Copy.included)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Theme.muted)
                            .textCase(.uppercase)
                            .tracking(1.1)
                        IconRow(symbol: "book.closed", title: Copy.featureTollsTitle, detail: Copy.featureTollsBody)
                        IconRow(symbol: "list.bullet.rectangle", title: Copy.featureLedgerTitle, detail: Copy.featureLedgerBody)
                        IconRow(symbol: "square.grid.2x2", title: Copy.featureAppsTitle, detail: Copy.featureAppsBody)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    TrialTimeline(price: yearly)
                    PriceCard(yearly: yearly, monthly: monthly)
                    if productMissing {
                        Text(Copy.productMissing)
                            .font(.footnote)
                            .foregroundStyle(Theme.muted)
                    }
                    if let message {
                        Text(message)
                            .font(.footnote)
                            .foregroundStyle(Theme.signal)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            .scrollEdgeEffectStyle(.soft, for: .top)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 10) {
                    Button(buttonTitle, action: onStart)
                        .buttonStyle(SignalButton())
                        .disabled(productMissing)
                    Button(Copy.notNow, action: onNotNow)
                        .buttonStyle(QuietButton())
                    Text(Copy.trialTerms(price: yearly))
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                    HStack(spacing: 22) {
                        Button(Copy.restore, action: onRestore)
                        Button(Copy.terms, action: onTerms)
                        Button(Copy.privacy, action: onPrivacy)
                    }
                    .font(.footnote)
                    .buttonStyle(.plain)
                    .foregroundStyle(Theme.muted)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .background(Theme.ink)
            }
        }
        .overlay(alignment: .top) {
            LinearGradient(
                colors: [Theme.ink, Theme.ink, Theme.ink.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 108)
            .frame(maxWidth: .infinity)
            .offset(y: -62)
            .allowsHitTesting(false)
        }
        .accessibilityIdentifier("paywall-screen")
    }

    private var buttonTitle: String {
        introEligible ? Copy.startTrial : Copy.subscribe(price: yearly)
    }
}
