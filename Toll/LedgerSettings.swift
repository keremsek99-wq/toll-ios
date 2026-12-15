import FamilyControls
import SwiftUI
import TollKit
import UIKit

struct LedgerView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(Copy.ledgerTitle)
                        .font(Typo.title)
                    Kicker(text: Copy.thisWeek)
                    HStack(spacing: 8) {
                        StatTile(value: "\(turnedBack)", label: Copy.statTurnedBack, inked: true)
                        StatTile(value: "\(crossings)", label: Copy.statCrossings)
                        StatTile(value: "\(minutes)", label: Copy.statMinutes)
                    }
                    Text(Copy.today)
                        .font(.headline)
                    if today.isEmpty && earlier.isEmpty {
                        Text(Copy.emptyLedger).foregroundStyle(Theme.muted)
                    }
                    ForEach(today) { event in
                        eventRow(event)
                    }
                    if !earlier.isEmpty {
                        Text(Copy.earlier)
                            .font(.headline)
                            .padding(.top, 8)
                        ForEach(earlier) { event in
                            eventRow(event)
                        }
                    }
                    if !model.snapshot.keptLines.isEmpty || model.snapshot.events.contains(where: { $0.kind == "accessOff" }) {
                        Text(Copy.notes)
                            .font(.headline)
                            .padding(.top, 8)
                        if model.snapshot.events.contains(where: { $0.kind == "accessOff" }) {
                            Text(Copy.accessUnknown)
                                .font(.footnote)
                                .foregroundStyle(Theme.muted)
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
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(event.at.formatted(date: .omitted, time: .shortened))
                    .font(.body.monospaced())
                    .lineLimit(1)
                    .fixedSize()
                    .frame(minWidth: 84, alignment: .leading)
                if event.token != nil {
                    TokenLabel(token: event.token, fallback: "")
                }
                Text(event.summary)
                    .font(.body.monospaced())
            }
            if let note = event.note {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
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

    var body: some View {
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(Copy.settingsTitle)
                        .font(Typo.title)
                    LabeledContent(Copy.screenTimeRow, value: model.authApproved ? Copy.screenTimeOn : Copy.screenTimeOff)
                    Text(Copy.screenTimeOffNote)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                    if !model.authApproved {
                        Button(Copy.allowInSettings) { openSettings() }
                            .buttonStyle(OutlineButton())
                        Button(Copy.askNow) { Task { await model.requestScreenTime() } }
                            .buttonStyle(InkButton())
                    }
                    Button(Copy.changeGate) {
                        selection = TokenCoding.decodeSelection(model.snapshot.selectionData) ?? FamilyActivitySelection()
                        showPicker = true
                    }
                    .buttonStyle(OutlineButton())
                    Text(Copy.loosenExplain)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                    ForEach(model.snapshot.loosen) { request in
                        VStack(alignment: .leading, spacing: 6) {
                            TokenLabel(token: request.token, fallback: "An app")
                            Text(request.applyAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.footnote)
                                .foregroundStyle(Theme.muted)
                            Button(Copy.cancelRemoval) { model.cancelLoosen(request.id) }
                                .font(.footnote)
                        }
                    }
                    Text(Copy.emergencyTitle).font(.headline)
                    Text(Copy.emergencyBody).foregroundStyle(Theme.muted)
                    Text(Copy.emergencySeal).font(.system(.body, design: .serif))
                    if GateService.emergencyAvailable(snapshot: model.snapshot) {
                        Button(Copy.emergencyButton) { confirmEmergency = true }
                            .buttonStyle(OutlineButton())
                    } else {
                        Text(Copy.emergencyCooling).foregroundStyle(Theme.muted)
                    }
                    Toggle(isOn: Binding(get: { model.snapshot.stepsEnabled }, set: { model.setStepsEnabled($0) })) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Copy.countsTitle)
                            Text(Copy.countsBody).font(.footnote).foregroundStyle(Theme.muted)
                        }
                    }
                    .tint(Theme.accent)
                    Toggle(isOn: $soundsOn) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Copy.soundsTitle)
                            Text(Copy.soundsBody).font(.footnote).foregroundStyle(Theme.muted)
                        }
                    }
                    .tint(Theme.accent)
                    NavigationLink(value: Route.diagnostics) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Copy.diagnostics)
                            Text(Copy.diagnosticsBody).font(.footnote).foregroundStyle(Theme.muted)
                        }
                    }
                    Button(Copy.restore) {
                        Task {
                            await subscriptions.restore()
                            model.noteRestored(subscriptions)
                        }
                    }
                    .buttonStyle(OutlineButton())
                    if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                        Link(Copy.manageSubscription, destination: url)
                    }
                    NavigationLink(value: Route.privacy) { Text(Copy.privacy) }
                    NavigationLink(value: Route.terms) { Text(Copy.terms) }
                    if let message = subscriptions.message {
                        Text(message).foregroundStyle(Theme.text)
                    }
                    Button(Copy.erase, role: .destructive) { confirmErase = true }
                        .padding(.top, 12)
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
