import FamilyControls
import SwiftUI
import TollKit

struct WelcomeView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                ClerkView(mood: .fresh, size: 168)
                Text(Copy.welcomeTitle)
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                Text(Copy.welcomeBody)
                    .font(.title3)
                    .foregroundStyle(Theme.muted)
                Text(Copy.welcomeFoot)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Button(Copy.continueTitle) { model.setStage("source") }
                    .buttonStyle(SignalButton())
            }
            .padding(24)
        }
    }
}

struct HonestyView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text(Copy.honestyTitle)
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    Text(Copy.honestyLead)
                        .foregroundStyle(Theme.muted)
                    Surface {
                        VStack(alignment: .leading, spacing: 16) {
                            IconRow(symbol: "hourglass", title: Copy.screenTimeTitle, detail: Copy.screenTimeBody)
                            IconRow(symbol: "bell", title: Copy.notificationsTitle, detail: Copy.notificationsBody)
                            IconRow(symbol: "mic", title: Copy.microphoneTitle, detail: Copy.microphoneBody)
                            IconRow(symbol: "lock", title: Copy.staysTitle, detail: Copy.staysBody)
                        }
                    }
                    Text(Copy.screenTimeOffNote)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                    Button(Copy.askNow) { model.setStage("screenTime") }
                        .buttonStyle(SignalButton())
                        .padding(.top, 8)
                }
                .padding(24)
            }
        }
    }
}

struct ScreenTimeStep: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 20) {
                GateMark(side: 112)
                Text(Copy.screenTimeTitle)
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                Text(Copy.screenTimeBody)
                    .foregroundStyle(Theme.muted)
                Text(Copy.askNext)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                if let banner = model.banner {
                    Text(banner).foregroundStyle(Theme.accentText)
                }
                Spacer()
                Button(Copy.askNow) {
                    Task { await model.requestScreenTime() }
                }
                .buttonStyle(SignalButton())
                Button(Copy.notNow) { model.skipToHome() }
                    .buttonStyle(QuietButton())
            }
            .padding(24)
        }
    }
}

struct PickView: View {
    @EnvironmentObject private var model: AppModel
    @State private var selection = FamilyActivitySelection()

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: "square.grid.2x2")
                        .foregroundStyle(Theme.accentText)
                    Text(Copy.pickTitle)
                        .font(.system(.title3, design: .rounded).weight(.semibold))
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                Text(Copy.pickBody)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .padding(.horizontal, 24)
                FamilyActivityPicker(selection: $selection)
                    .frame(minHeight: 420)
                if let banner = model.banner {
                    Text(banner)
                        .font(.footnote)
                        .foregroundStyle(Theme.accentText)
                        .padding(.horizontal, 24)
                }
                Button(Copy.useThisGate) { model.saveSelection(selection) }
                    .buttonStyle(SignalButton())
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
            }
        }
    }
}

// MARK: - Onboarding v2 stages, bound to the app model

struct SourceView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        SourceScreen { model.answerHeardFrom($0) }
    }
}

struct HoursView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        HoursScreen { model.answerBand($0) }
    }
}

struct NumberView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NumberScreen(
            hours: model.scrollBand?.hoursPerDay ?? 0,
            onTry: { model.startDemo() },
            onSkip: { model.finishDemo(completed: false) }
        )
    }
}

/// One page of the reading toll before any permission or purchase. Opens nothing.
struct DemoCrossingView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        ReadingView(demo: true) { completed in
            model.finishDemo(completed: completed)
        }
    }
}
