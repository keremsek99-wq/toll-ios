import FamilyControls
import SwiftUI
import TollKit

struct WelcomeView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 20) {
                Spacer()
                Text(Copy.welcomeTitle)
                    .font(.system(size: 56, weight: .regular, design: .serif))
                Text(Copy.welcomeBody)
                    .font(.title3)
                    .foregroundStyle(Theme.muted)
                Text(Copy.welcomeFoot)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                Spacer()
                Button(Copy.continueTitle) { model.setStage("honesty") }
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
                        .font(.system(.largeTitle, design: .serif))
                    Text(Copy.honestyLead)
                        .foregroundStyle(Theme.muted)
                    block(Copy.screenTimeTitle, Copy.screenTimeBody)
                    block(Copy.notificationsTitle, Copy.notificationsBody)
                    block(Copy.microphoneTitle, Copy.microphoneBody)
                    block(Copy.staysTitle, Copy.staysBody)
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

    private func block(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(body).foregroundStyle(Theme.muted)
        }
    }
}

struct ScreenTimeStep: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 20) {
                Text(Copy.screenTimeTitle)
                    .font(.system(.largeTitle, design: .serif))
                Text(Copy.screenTimeBody)
                    .foregroundStyle(Theme.muted)
                Text("iOS asks next. Choose Continue, then confirm.")
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
                if let banner = model.banner {
                    Text(banner).foregroundStyle(Theme.signal)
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
                Text(Copy.pickTitle)
                    .font(.system(.title, design: .serif))
                    .padding(.horizontal, 24)
                Text(Copy.pickBody)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                    .padding(.horizontal, 24)
                FamilyActivityPicker(selection: $selection)
                    .frame(minHeight: 420)
                if let banner = model.banner {
                    Text(banner)
                        .font(.footnote)
                        .foregroundStyle(Theme.signal)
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
