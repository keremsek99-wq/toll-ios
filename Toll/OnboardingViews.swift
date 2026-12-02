import FamilyControls
import SwiftUI
import TollKit

struct WelcomeView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        PaperScreen {
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                GateMark(side: 132)
                Text(Copy.welcomeTitle)
                    .font(.system(size: 56, weight: .semibold))
                Text(Copy.welcomeBody)
                    .font(.title3)
                    .foregroundStyle(Theme.slate)
                Text(Copy.welcomeFoot)
                    .font(.footnote)
                    .foregroundStyle(Theme.slate)
                Spacer()
                Button(Copy.continueTitle) { model.setStage("honesty") }
                    .buttonStyle(InkButton())
            }
            .padding(24)
        }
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
                        .foregroundStyle(Theme.slate)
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
                        .foregroundStyle(Theme.slate)
                    Button(Copy.askNow) { model.setStage("screenTime") }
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
                GateMark(side: 112)
                Text(Copy.screenTimeTitle)
                    .font(Typo.title)
                Text(Copy.screenTimeBody)
                    .foregroundStyle(Theme.slate)
                Text(Copy.askNext)
                    .font(.footnote)
                    .foregroundStyle(Theme.slate)
                if let banner = model.banner {
                    Text(banner).foregroundStyle(Theme.ink)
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
                HStack(spacing: 12) {
                    Image(systemName: "square.grid.2x2")
                        .foregroundStyle(Theme.ink)
                    Text(Copy.pickTitle)
                        .font(.title3.weight(.semibold))
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                Text(Copy.pickBody)
                    .font(.subheadline)
                    .foregroundStyle(Theme.slate)
                    .padding(.horizontal, 24)
                FamilyActivityPicker(selection: $selection)
                    .frame(minHeight: 420)
                if let banner = model.banner {
                    Text(banner)
                        .font(.footnote)
                        .foregroundStyle(Theme.ink)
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
