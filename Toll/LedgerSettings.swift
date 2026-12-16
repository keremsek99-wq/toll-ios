import FamilyControls
import SwiftUI
import TollKit
import UIKit

struct LedgerView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        DarkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Kicker(text: Copy.ledgerTitle + " \u{00B7} " + Copy.thisWeek, color: Theme.mutedOnDark)
                    HStack(alignment: .lastTextBaseline, spacing: 14) {
                        GiantText(text: "\(turnedBack)", size: 220, color: Theme.ground)
                            .compact(height: 180)
                        Text(Copy.ledgerBig)
                            .font(Fonts.display(32, relativeTo: .title))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(turnedBack) \(Copy.statTurnedBack)")
                    HStack(spacing: 20) {
                        Text(Copy.crossingsCount(crossings))
                        Text(Copy.minutesCount(minutes))
                    }
                    .font(Fonts.strong(19))
                    Kicker(text: Copy.today, color: Theme.mutedOnDark)
                        .padding(.top, 8)
                    if today.isEmpty && earlier.isEmpty {
                        Text(Copy.emptyLedger).foregroundStyle(Theme.mutedOnDark)
                    }
                    ForEach(today) { event in
                        eventRow(event)
                    }
                    if !earlier.isEmpty {
                        Kicker(text: Copy.earlier, color: Theme.mutedOnDark)
                            .padding(.top, 8)
                        ForEach(earlier) { event in
                            eventRow(event)
                        }
                    }
                    if !model.snapshot.keptLines.isEmpty || model.snapshot.events.contains(where: { $0.kind == "accessOff" }) {
                        Kicker(text: Copy.notes, color: Theme.mutedOnDark)
                            .padding(.top, 8)
                        if model.snapshot.events.contains(where: { $0.kind == "accessOff" }) {
                            Text(Copy.accessUnknown)
                                .font(.footnote)
                                .foregroundStyle(Theme.mutedOnDark)
                        }
                        ForEach(model.snapshot.keptLines.suffix(12).reversed()) { line in
                            Text(line.text)
                                .font(.system(.body, design: .serif))
                        }
                    }
                }
                .padding(24)
            }
        }
        .navigationTitle(Copy.ledger)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Theme.text, for: .navigationBar)
        .toolbar { ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1).accessibilityHidden(true) } }
    }

    private var weekEvents: [LedgerEvent] {
        let start = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? .distantPast
        return model.snapshot.events.filter { $0.at >= start }
    }

    private var today: [LedgerEvent] {
        Array(model.snapshot.events.filter { Calendar.current.isDateInToday($0.at) }.reversed())
    }

    private var earlier: [LedgerEvent] {
        Array(weekEvents.filter { !Calendar.current.isDateInToday($0.at) }.reversed())
    }

    private var turnedBack: Int { weekEvents.filter { $0.kind == "turnedBack" }.count }
    private var crossings: Int { weekEvents.filter { $0.kind == "paid" }.count }
    private var minutes: Int {
        weekEvents.filter { $0.kind == "paid" }.reduce(0) { partial, event in
            // Older events have no minutes field. Their summary starts with the number.
            partial + (event.minutes ?? Int(event.summary.split(separator: " ").first ?? "") ?? 0)
        }
    }

    private func eventRow(_ event: LedgerEvent) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(event.at.formatted(date: .omitted, time: .shortened))
                    .font(.subheadline.monospaced())
                    .foregroundStyle(Theme.mutedOnDark)
                    .lineLimit(1)
                    .fixedSize()
                    .frame(minWidth: 78, alignment: .leading)
                if event.token != nil {
                    TokenLabel(token: event.token, fallback: "")
                }
                Text(event.summary)
                    .font(Fonts.strong(18))
            }
            if let note = event.note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(Theme.mutedOnDark)
            }
            Rectangle()
                .fill(Theme.surface.opacity(0.2))
                .frame(height: 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var subscriptions: SubscriptionStore
    @State private var selection = FamilyActivitySelection()
    @State private var showPicker = false
    @State private var confirmEmergency = false
    @State private var confirmErase = false
    @AppStorage(Feedback.soundsKey) private var soundsOn = true
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(Copy.settingsTitle)
                        .font(Fonts.display(44, relativeTo: .largeTitle))
                    tile {
                        HStack(alignment: .firstTextBaseline) {
                            Text(Copy.screenTimeRow).font(Fonts.strong(20))
                            Spacer()
                            Text(model.authApproved ? Copy.screenTimeOn : Copy.screenTimeOff)
                                .font(Fonts.strong(16))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(model.authApproved ? Theme.ground : Theme.accent, in: Capsule())
                        }
                        Text(Copy.screenTimeOffNote)
                            .font(.footnote)
                            .foregroundStyle(Theme.muted)
                        if !model.authApproved {
                            Button(Copy.askNow) { Task { await model.requestScreenTime() } }
                                .buttonStyle(InkButton())
                            Button(Copy.allowInSettings) { openSettings() }
                                .buttonStyle(OutlineButton())
                        }
                    }
                    tile {
                        Text(Copy.rulesGateTile).font(Fonts.strong(20))
                        Text(Copy.loosenExplain)
                            .font(.footnote)
                            .foregroundStyle(Theme.muted)
                        ForEach(model.snapshot.loosen) { request in
                            VStack(alignment: .leading, spacing: 4) {
                                TokenLabel(token: request.token, fallback: "An app")
                                Text(request.applyAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.footnote)
                                    .foregroundStyle(Theme.muted)
                                Button(Copy.cancelRemoval) { model.cancelLoosen(request.id) }
                                    .font(.footnote.weight(.semibold))
                            }
                        }
                        Button(Copy.changeGate) {
                            selection = TokenCoding.decodeSelection(model.snapshot.selectionData) ?? FamilyActivitySelection()
                            showPicker = true
                        }
                        .buttonStyle(InkButton())
                    }
                    tile(fill: Theme.text) {
                        Text(Copy.emergencyTitle)
                            .font(Fonts.strong(20))
                            .foregroundStyle(Theme.ground)
                        Text(Copy.emergencyBody)
                            .font(.subheadline)
                            .foregroundStyle(Theme.mutedOnDark)
                        Text(Copy.emergencySeal)
                            .font(.system(.body, design: .serif))
                            .foregroundStyle(Theme.surface)
                        if GateService.emergencyAvailable(snapshot: model.snapshot) {
                            Button(Copy.emergencyButton) { confirmEmergency = true }
                                .buttonStyle(SunButton())
                        } else {
                            Text(Copy.emergencyCooling).foregroundStyle(Theme.mutedOnDark)
                        }
                    }
                    let toggles = Group {
                        toggleTile(title: Copy.soundsTitle, body: Copy.soundsBody, isOn: $soundsOn)
                        toggleTile(
                            title: Copy.countsTitle,
                            body: Copy.countsBody,
                            isOn: Binding(get: { model.snapshot.stepsEnabled }, set: { model.setStepsEnabled($0) })
                        )
                    }
                    if typeSize.isAccessibilitySize {
                        VStack(spacing: 12) { toggles }
                    } else {
                        HStack(alignment: .top, spacing: 12) { toggles }
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let url = reviewURL {
                        Link(destination: url) {
                            tile(fill: Theme.accent) {
                                HStack {
                                    Text(Copy.rateToll).font(Fonts.strong(20))
                                    Spacer()
                                    Image(systemName: "star.fill")
                                }
                                Text(Copy.rateTollBody).font(.footnote)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    Kicker(text: Copy.rulesMore)
                        .padding(.top, 8)
                    VStack(spacing: 0) {
                        NavigationLink(value: Route.diagnostics) { row(Copy.diagnostics, detail: Copy.diagnosticsBody) }
                        Button {
                            Task {
                                await subscriptions.restore()
                                model.noteRestored(subscriptions)
                            }
                        } label: { row(Copy.restore) }
                        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                            Link(destination: url) { row(Copy.manageSubscription) }
                        }
                        NavigationLink(value: Route.privacy) { row(Copy.privacy) }
                        NavigationLink(value: Route.terms) { row(Copy.terms) }
                    }
                    .buttonStyle(.plain)
                    if let message = subscriptions.message {
                        Text(message).foregroundStyle(Theme.text)
                    }
                    Button(Copy.erase, role: .destructive) { confirmErase = true }
                        .font(Fonts.strong(16))
                        .foregroundStyle(Theme.accentText)
                        .frame(minHeight: 44)
                        .padding(.top, 8)
                    Text(Copy.eraseBody)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                }
                .padding(24)
            }
        }
        .navigationTitle(Copy.rules)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1).accessibilityHidden(true) } }
        .sheet(isPresented: $showPicker) {
            NavigationStack {
                FamilyActivityPicker(selection: $selection)
                    .frame(minHeight: 520)
                    .navigationTitle(Copy.changeGate)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(Copy.done) {
                                model.saveSelection(selection)
                                showPicker = false
                            }
                        }
                    }
            }
        }
        .confirmationDialog(Copy.emergencyTitle, isPresented: $confirmEmergency, titleVisibility: .visible) {
            Button(Copy.emergencyButton) { model.startEmergency() }
            Button(Copy.close, role: .cancel) {}
        } message: {
            Text(Copy.emergencyBody)
        }
        .confirmationDialog(Copy.erase, isPresented: $confirmErase, titleVisibility: .visible) {
            Button(Copy.eraseConfirm, role: .destructive) { model.erase() }
            Button(Copy.close, role: .cancel) {}
        } message: {
            Text(Copy.eraseBody)
        }
    }

    private var reviewURL: URL? {
        guard !TollConfig.appStoreID.isEmpty else { return nil }
        return URL(string: "https://apps.apple.com/app/id\(TollConfig.appStoreID)?action=write-review")
    }

    private func tile<Content: View>(fill: Color = Theme.surface, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) { content() }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
    }

    private func toggleTile(title: String, body: String, isOn: Binding<Bool>) -> some View {
        tile {
            HStack(alignment: .top) {
                Text(title).font(Fonts.strong(18))
                Spacer(minLength: 4)
                Toggle(title, isOn: isOn)
                    .labelsHidden()
                    .tint(Theme.accent)
            }
            Text(body)
                .font(.footnote)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func row(_ title: String, detail: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title).font(Fonts.strong(17))
                Spacer()
                Image(systemName: "chevron.right").font(.footnote.weight(.bold))
            }
            if let detail {
                Text(detail).font(.footnote).foregroundStyle(Theme.muted)
            }
        }
        .foregroundStyle(Theme.text)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.text.opacity(0.2)).frame(height: 2) }
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

struct DiagnosticsView: View {
    @State private var text = ""

    var body: some View {
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(Copy.diagnostics)
                        .font(Typo.title)
                    Text(Copy.diagnosticsBody)
                        .foregroundStyle(Theme.muted)
                    if text.isEmpty {
                        Text(Copy.emptyLedger).foregroundStyle(Theme.muted)
                    } else {
                        Text(text)
                            .font(.caption.monospaced())
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if !text.isEmpty {
                        ShareLink(item: text)
                    }
                }
                .padding(24)
            }
        }
        .navigationTitle(Copy.diagnostics)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { text = DiagnosticLog.text() }
    }
}
