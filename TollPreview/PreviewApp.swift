import SwiftUI
import TollKit

@main
struct PreviewApp: App {
    init() { Fonts.register() }

    var body: some Scene {
        WindowGroup {
            if SnapshotLaunch.name.hasPrefix("screen-") || SnapshotLaunch.name.hasPrefix("store-") {
                ScreenPreview(name: SnapshotLaunch.name)
            } else if SnapshotLaunch.name.hasPrefix("onboarding-") {
                SnapshotOnboarding(name: SnapshotLaunch.name)
            } else {
                SnapshotPaywall(content: SnapshotCatalog.content(for: SnapshotLaunch.name))
            }
        }
    }
}

private struct SnapshotOnboarding: View {
    var name: String

    var body: some View {
        switch name {
        case "onboarding-source":
            SourceScreen(onPick: { _ in })
        case "onboarding-hours":
            HoursScreen(onPick: { _ in })
        default:
            NumberScreen(hours: 5, onTry: {}, onSkip: {})
        }
    }
}

private struct ScreenPreview: View {
    var name: String
    @StateObject private var model: AppModel
    @StateObject private var subscriptions: SubscriptionStore

    @MainActor
    init(name: String) {
        self.name = name
        let model = AppModel()
        ScreenFixtures.apply(name, to: model)
        _model = StateObject(wrappedValue: model)
        _subscriptions = StateObject(wrappedValue: SubscriptionStore())
    }

    var body: some View {
        Group {
            switch name {
            case "screen-welcome":
                WelcomeView()
            case "screen-honesty":
                HonestyView()
            case "screen-screentime":
                ScreenTimeStep()
            case "screen-pick":
                PickView()
            case "screen-spoken":
                SpokenView()
            case "screen-reading":
                ReadingView(demo: true, onDemoDone: { _ in })
            case "store-reading":
                ReadingView()
            default:
                ReadyView()
            }
        }
        .environmentObject(model)
        .environmentObject(subscriptions)
        .accessibilityIdentifier(name)
    }
}

private struct SnapshotPaywall: View {
    @State private var selection: PaywallSelection
    var content: PaywallContent

    init(content: PaywallContent) {
        self.content = content
        _selection = State(initialValue: content.selection)
    }

    var body: some View {
        PaywallScreen(
            selection: $selection,
            content: content,
            purchasing: false,
            onStart: {},
            onClose: {},
            onRestore: {},
            onTerms: {},
            onPrivacy: {},
            onRetry: {},
            days: OnboardingMath.daysPerYear(hoursPerDay: 3)
        )
    }
}

private enum SnapshotCatalog {
    static func content(for name: String) -> PaywallContent {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 12)) ?? Date()
        switch name {
        case "paywall-usd-monthly":
            return PaywallContent.fixture(
                selection: .monthly,
                yearly: "$39.99",
                yearlyMonth: "$3.33",
                monthly: "$6.99",
                save: 52,
                now: now,
                notificationsAllowed: true
            )
        case "paywall-try-yearly":
            return PaywallContent.fixture(
                selection: .annual,
                yearly: "₺1.999,99",
                yearlyMonth: "₺166,67",
                monthly: "₺399,99",
                save: 58,
                now: now,
                notificationsAllowed: true
            )
        case "paywall-try-monthly":
            return PaywallContent.fixture(
                selection: .monthly,
                yearly: "₺1.999,99",
                yearlyMonth: "₺166,67",
                monthly: "₺399,99",
                save: 58,
                now: now,
                notificationsAllowed: true
            )
        default:
            return PaywallContent.fixture(
                selection: .annual,
                yearly: "$39.99",
                yearlyMonth: "$3.33",
                monthly: "$6.99",
                save: 52,
                now: now,
                notificationsAllowed: true
            )
        }
    }
}
