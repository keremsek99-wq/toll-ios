import SwiftUI
import TollKit

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            switch model.snapshot.stage {
            case "source":
                SourceView()
            case "hours":
                HoursView()
            case "number":
                NumberView()
            case "demo":
                DemoCrossingView()
            case "honesty":
                HonestyView()
            case "screenTime":
                ScreenTimeStep()
            case "pick":
                PickView()
            case "paywall":
                PaywallView()
            case "ready":
                ReadyView()
            default:
                WelcomeView()
            }
        }
        .task {
            await model.bootstrap(subscriptions: subscriptions)
            await subscriptions.listen()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await model.reloadFromDisk(subscriptions: subscriptions) }
        }
        .onChange(of: subscriptions.level) { _, _ in
            model.syncEntitlement(subscriptions)
        }
        .onReceive(NotificationCenter.default.publisher(for: .tollOpenPay)) { _ in
            Task {
                await model.reloadFromDisk(subscriptions: subscriptions)
                model.wantsPay = true
            }
        }
        .onChange(of: model.wantsPay) { _, wants in
            guard wants else { return }
            model.wantsPay = false
            guard model.snapshot.pending != nil else { return }
            if subscriptions.isEntitled && !model.snapshot.paywallDeferred {
                if model.snapshot.stage != "ready" {
                    model.snapshot.stage = "ready"
                    SnapshotStore.save(model.snapshot)
                }
                if model.routes.last != .toll {
                    model.routes.append(.toll)
                }
            } else if model.snapshot.stage == "ready" {
                model.setStage("paywall")
            }
        }
    }
}

private struct ReadyView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NavigationStack(path: Binding(get: { model.routes }, set: { model.routes = $0 })) {
            HomeView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .toll:
                        TollChoiceView()
                    case .reading:
                        ReadingView()
                    case .spoken:
                        SpokenView()
                    case .opened:
                        AfterOpenView()
                    case .ledger:
                        LedgerView()
                    case .settings:
                        SettingsView()
                    case .diagnostics:
                        DiagnosticsView()
                    case .privacy:
                        ProseView(title: Copy.privacyTitle, text: Copy.privacyBody)
                    case .terms:
                        ProseView(title: Copy.termsTitle, text: Copy.termsBody(price: "$39.99"))
                    }
                }
        }
    }
}

struct ProseView: View {
    @EnvironmentObject private var subscriptions: SubscriptionStore
    var title: String
    var text: String

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(title)
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    Text(resolved)
                        .font(.body)
                        .foregroundStyle(Theme.muted)
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var resolved: String {
        text.replacingOccurrences(of: "$39.99", with: subscriptions.priceText)
    }
}
