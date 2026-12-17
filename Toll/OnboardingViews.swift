import FamilyControls
import SwiftUI
import TollKit

struct WelcomeView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        SplitScreen {
            VStack(alignment: .leading, spacing: 0) {
                Kicker(text: Copy.appName)
                    .padding(.bottom, 4)
                ForEach(Copy.welcomeWords, id: \.self) { word in
                    GiantText(text: word, size: 104)
                        .compact(height: 96)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .trailing) {
                ClerkView(mood: .fresh, size: 170)
                    .offset(x: 34, y: -34)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Copy.welcomeBody)
            .accessibilityAddTraits(.isHeader)
        } sheet: {
            welcomeStep(1, Copy.welcomeStepPick)
            welcomeStep(2, Copy.welcomeStepPay)
            welcomeStep(3, Copy.welcomeStepRise)
            Spacer(minLength: 12)
            Button(Copy.continueTitle) { model.setStage("source") }
                .buttonStyle(SunButton())
            Text(Copy.welcomeFoot)
                .font(.footnote)
                .foregroundStyle(Theme.mutedOnDark)
                .frame(maxWidth: .infinity)
        }
    }
}

private func welcomeStep(_ number: Int, _ text: String) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 12) {
        Text("\(number)")
            .font(Fonts.display(22, relativeTo: .title3))
            .foregroundStyle(Theme.ground)
            .frame(minWidth: 18, alignment: .leading)
            .accessibilityHidden(true)
        Text(text)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct HonestyView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .center, spacing: 14) {
                        GiantText(text: "1", size: 280, color: Theme.text)
                            .compact(height: 230)
                        Text(Copy.honestyBig)
                            .font(Fonts.display(34, relativeTo: .title))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Copy.honestyTitle)
                    .accessibilityAddTraits(.isHeader)
                    VStack(alignment: .leading, spacing: 4) {
                        Kicker(text: Copy.honestyNeeded)
                        Text(Copy.screenTimeTitle)
                            .font(Fonts.display(36, relativeTo: .title))
                        Text(Copy.screenTimeBody)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(Theme.text)
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.surface, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
                    VStack(alignment: .leading, spacing: 8) {
                        Kicker(text: Copy.honestyLater, color: Theme.muted)
                        HStack(spacing: 8) {
                            laterChip(Copy.notificationsTitle)
                            laterChip(Copy.microphoneTitle)
                        }
                    }
                    Text(Copy.honestyStays)
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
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
        .overlay(alignment: .topTrailing) {
            ClerkView(mood: .calm, size: 120)
                .offset(x: 34, y: 4)
        }
    }

    private func laterChip(_ title: String) -> some View {
        Text(title)
            .font(Fonts.strong(17))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.text.opacity(0.35), lineWidth: 3))
    }
}

struct ScreenTimeStep: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        PaperScreen {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    Kicker(text: Copy.stepOneOfTwo, color: Theme.muted)
                    Spacer()
                    ClerkView(mood: .fresh, size: 110)
                        .accessibilityHidden(true)
                }
                Text(Copy.screenTimeTitle)
                    .font(Fonts.display(52, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.text)
                    .fixedSize(horizontal: false, vertical: true)
                Text(Copy.screenTimeBody)
                    .font(Fonts.medium(18))
                    .fixedSize(horizontal: false, vertical: true)
                Text(Copy.askNext)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                if let banner = model.banner {
                    Text(banner)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.text)
                }
                Spacer(minLength: 12)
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
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Kicker(text: Copy.stepTwoOfTwo)
                    Text(Copy.pickTitle)
                        .font(Fonts.display(32, relativeTo: .title))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.trailing, 70)
                    Text(Copy.pickBody)
                        .font(.subheadline)
                        .foregroundStyle(Theme.muted)
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .overlay(alignment: .topTrailing) {
                    ClerkView(mood: .bored, size: 100)
                        .offset(x: 18, y: -4)
                        .accessibilityHidden(true)
                }
                FamilyActivityPicker(selection: $selection)
                    .frame(minHeight: 420)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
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
