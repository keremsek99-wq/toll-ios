import FamilyControls
import SwiftUI
import TollKit

struct WelcomeView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        PaperScreen {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                ClerkView(mood: .fresh, size: 220)
                VStack(alignment: .leading, spacing: 2) {
                    Text(Copy.welcomeTitle)
                        .font(Fonts.display(60))
                    Text(Copy.welcomeBody)
                        .font(Fonts.strong(24))
                }
                VStack(alignment: .leading, spacing: 14) {
                    welcomeStep("square.grid.2x2.fill", Copy.welcomeStepPick)
                    welcomeStep("book.fill", Copy.welcomeStepPay)
                    welcomeStep("chart.bar.fill", Copy.welcomeStepRise)
                }
                Text(Copy.welcomeFoot)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Button(Copy.continueTitle) { model.setStage("source") }
                    .buttonStyle(InkButton())
            }
            .padding(24)
        }
    }
}

private func welcomeStep(_ symbol: String, _ text: String) -> some View {
    HStack(spacing: 14) {
        Image(systemName: symbol)
            .font(.body.weight(.semibold))
            .foregroundStyle(Theme.ground)
            .frame(width: 36, height: 36)
            .background(Theme.text, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .accessibilityHidden(true)
        Text(text)
            .font(.body.weight(.medium))
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct HonestyView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text(Copy.honestyTitle)
                        .font(Typo.title)
                    Text(Copy.honestyLead)
                        .foregroundStyle(Theme.muted)
                    SlipSurface {
                        VStack(alignment: .leading, spacing: 16) {
                            PaperIconRow(symbol: "hourglass", title: Copy.screenTimeTitle, detail: Copy.screenTimeBody)
                            PaperIconRow(symbol: "bell", title: Copy.notificationsTitle, detail: Copy.notificationsBody)
                            PaperIconRow(symbol: "mic", title: Copy.microphoneTitle, detail: Copy.microphoneBody)
                            PaperIconRow(symbol: "lock", title: Copy.staysTitle, detail: Copy.staysBody)
                        }
                    }
                    Text(Copy.screenTimeOffNote)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                    Button(Copy.askNow) {
                        // One tap: move to the Screen Time step and raise the iOS prompt over it.
                        model.setStage("screenTime")
                        Task { await model.requestScreenTime() }
                    }
                    .buttonStyle(InkButton())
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
        PaperScreen {
            VStack(alignment: .leading, spacing: 20) {
                GateScene(mood: .fresh, size: 150)
                Text(Copy.screenTimeTitle)
                    .font(Typo.title)
                Text(Copy.screenTimeBody)
                    .foregroundStyle(Theme.muted)
                Text(Copy.askNext)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                if let banner = model.banner {
                    Text(banner).foregroundStyle(Theme.text)
                }
                Spacer()
                Button(Copy.askNow) {
                    Task { await model.requestScreenTime() }
                }
                .buttonStyle(InkButton())
                Button(Copy.notNow) { model.skipToHome() }
                    .buttonStyle(OutlineButton())
            }
            .padding(24)
        }
    }
}

struct PickView: View {
    @EnvironmentObject private var model: AppModel
    @State private var selection = FamilyActivitySelection()

    var body: some View {
        PaperScreen {
            VStack(alignment: .leading, spacing: 12) {
                Text(Copy.pickTitle)
                    .font(Fonts.display(28))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                Text(Copy.pickBody)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .padding(.horizontal, 24)
                FamilyActivityPicker(selection: $selection)
                    .frame(minHeight: 420)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
                    .padding(.horizontal, 16)
                if let banner = model.banner {
                    Text(banner)
                        .font(.footnote)
                        .foregroundStyle(Theme.text)
                        .padding(.horizontal, 24)
                }
                Button(Copy.useThisGate) { model.saveSelection(selection) }
                    .buttonStyle(InkButton())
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
        HoursScreen { model.answerHours($0) }
    }
}

struct NumberView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NumberScreen(
            hours: model.scrollHours ?? 0,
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
