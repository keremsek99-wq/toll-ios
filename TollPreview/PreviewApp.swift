import SwiftUI

@main
struct PreviewApp: App {
    var body: some Scene {
        WindowGroup {
            preview
        }
    }

    @ViewBuilder
    private var preview: some View {
        switch SnapshotLaunch.name {
        case "paywall-usd":
            PaywallScreen(
                yearly: "$39.99",
                monthly: "$3.33",
                introEligible: true,
                productMissing: false,
                message: nil,
                onStart: {},
                onNotNow: {},
                onRestore: {},
                onTerms: {},
                onPrivacy: {}
            )
        default:
            PaywallScreen(
                yearly: "₺1.999,99",
                monthly: "₺166,67",
                introEligible: true,
                productMissing: false,
                message: nil,
                onStart: {},
                onNotNow: {},
                onRestore: {},
                onTerms: {},
                onPrivacy: {}
            )
        }
    }
}
