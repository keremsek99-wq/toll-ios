import SwiftUI
import TollKit

struct TollChoiceView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if !model.snapshot.shieldsLive {
                        Text(Copy.homeGateBuilt)
                            .font(.system(.largeTitle, design: .rounded).weight(.bold))
                        Text(Copy.homeGateBuiltBody)
                            .foregroundStyle(Theme.muted)
                        Button(Copy.startTrial) { model.setStage("paywall") }
                            .buttonStyle(SignalButton())
                    }
                    ClerkView(mood: ClerkMood.atGate(pages: pages), size: 150)
                        .frame(maxWidth: .infinity)
                    Text(Copy.waitingKicker)
                        .font(.caption.monospaced())
                        .foregroundStyle(Theme.accentText)
                    if let pending = model.snapshot.pending {
                        TokenLabel(token: pending.token, fallback: pending.displayName)
                            .font(.title2)
                    }
                    if model.snapshot.shieldsLive {
                        Text(Copy.cameTheLongWay)
                            .foregroundStyle(Theme.muted)
                        Text(Copy.tollIs(pages: pages))
                            .font(.title3)
                        Button { model.beginReading() } label: {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: "book.closed")
                                    .foregroundStyle(Theme.accentText)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(Copy.readPages(pages: pages))
                                    Text(Copy.readDetail(words: words))
                                        .font(.footnote)
                                        .foregroundStyle(Theme.muted)
                                }
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(16)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        Button { model.beginSpoken() } label: {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: "waveform")
                                    .foregroundStyle(Theme.accentText)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(Copy.sayWhy)
                                    Text(Copy.sayDetail)
                                        .font(.footnote)
                                        .foregroundStyle(Theme.muted)
                                }
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(16)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        Text(Copy.earlyExitRule)
                            .font(.footnote)
                            .foregroundStyle(Theme.muted)
                    }
                    Button(Copy.turnBack) { model.turnBack() }
                        .buttonStyle(.plain)
                        .foregroundStyle(Theme.muted)
                        .padding(.top, 8)
                }
                .padding(24)
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    private var pages: Int { max(1, model.snapshot.pagesRequired) }

    private var words: Int {
        Passage.selection(count: pages, dayKey: dayKey).reduce(0) { $0 + $1.wordCount }
    }

    private var dayKey: String {
        model.snapshot.ladderDayKey.isEmpty ? Ladder.dayKey(for: Date()) : model.snapshot.ladderDayKey
    }
}

struct ReadingView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var pageIndex = 0
    @State private var elapsed: TimeInterval = 0
    @State private var endHeld: TimeInterval = 0
    @State private var endVisible = false
    @State private var selected: Int?

    /// Demo: one page during onboarding. It grants nothing and needs no permission.
    private let demo: Bool
    private let onDemoDone: ((Bool) -> Void)?

    init(demo: Bool = false, onDemoDone: ((Bool) -> Void)? = nil) {
        self.demo = demo
        self.onDemoDone = onDemoDone
    }

    private var passages: [Passage] {
        Passage.selection(count: demo ? 1 : max(1, model.chargedPages), dayKey: dayKey)
    }

    private var dayKey: String {
        model.snapshot.ladderDayKey.isEmpty ? Ladder.dayKey(for: Date()) : model.snapshot.ladderDayKey
    }

    private var passage: Passage? {
        guard passages.indices.contains(pageIndex) else { return nil }
        return passages[pageIndex]
    }

    var body: some View {
        let current = passage
        ZStack {
            Theme.page.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                if let current {
                    if demo {
                        Text(Copy.demoKicker)
                            .font(.footnote)
                            .foregroundStyle(Theme.text.opacity(0.6))
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "book.closed")
                        Text(Copy.pageHeading(index: pageIndex + 1, total: passages.count, words: current.wordCount))
                    }
                    .font(.caption.monospaced())
                    .foregroundStyle(Theme.text.opacity(0.7))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Theme.text.opacity(0.06), in: Capsule())
                    Text(current.title)
                        .font(.system(.title2, design: .serif))
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(Array(current.lines.enumerated()), id: \.offset) { index, line in
                                lineView(index: index, line: line, count: current.lines.count)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    progress(required: ReadingMath.minimumSeconds(wordCount: current.wordCount))
                    Text(linesOpen(current) ? Copy.linesOpen : Copy.linesClosed)
                        .font(.footnote)
                    Text(linesOpen(current) ? Copy.oneLine : Copy.noClock)
                        .font(.footnote)
                        .foregroundStyle(Theme.text.opacity(0.6))
                    Text(linesOpen(current) ? Copy.priceIsAttention : Copy.barCaption)
                        .font(.footnote)
                        .foregroundStyle(Theme.text.opacity(0.6))
                    Button(pageIndex + 1 == passages.count ? Copy.payTheToll : Copy.keepLine) {
                        keep(current)
                    }
                    .buttonStyle(SignalButton())
                    .disabled(selected == nil)
                    Button(demo ? Copy.skipDemo : Copy.turnBack) {
                        if demo { onDemoDone?(false) } else { model.turnBack() }
                    }
                        .buttonStyle(.plain)
                        .foregroundStyle(Theme.text.opacity(0.6))
                }
            }
            .padding(24)
            .foregroundStyle(Theme.text)
        }
        .preferredColorScheme(.light)
        .navigationBarBackButtonHidden(true)
        .onAppear { model.suspendReload = true }
        .onDisappear { model.suspendReload = false }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            var last = Date()
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(200))
                let now = Date()
                let delta = now.timeIntervalSince(last)
                last = now
                guard scenePhase == .active else { continue }
                elapsed += min(delta, 1)
                if endVisible {
                    endHeld += min(delta, 1)
                } else {
                    endHeld = 0
                }
            }
        }
    }

    private func linesOpen(_ passage: Passage) -> Bool {
        ReadingMath.pageIsComplete(
            endHeld: endHeld,
            elapsed: elapsed,
            required: ReadingMath.minimumSeconds(wordCount: passage.wordCount)
        )
    }

    private func lineView(index: Int, line: String, count: Int) -> some View {
        let open = passage.map { linesOpen($0) } ?? false
        let selectable = open && ReadingMath.secondHalf(lineCount: count).contains(index)
        return Group {
            if selectable {
                Button {
                    selected = index
                } label: {
                    lineBody(index: index, line: line, count: count, open: open, selectable: true)
                }
                .buttonStyle(.plain)
            } else {
                lineBody(index: index, line: line, count: count, open: open, selectable: false)
            }
        }
    }

    private func lineBody(index: Int, line: String, count: Int, open: Bool, selectable: Bool) -> some View {
        let row = HStack(alignment: .top, spacing: 10) {
            RoundedRectangle(cornerRadius: 2)
                .fill(selected == index ? Theme.accent : Color.clear)
                .frame(width: 3)
            Text(line)
                .font(.system(.title3, design: .serif))
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(open ? (selectable ? 1 : 0.45) : 0.35)
        }
        if index == count - 1 {
            return AnyView(row.onScrollVisibilityChange(threshold: 0.8) { visible in
                endVisible = visible
            })
        }
        return AnyView(row)
    }

    private func progress(required: TimeInterval) -> some View {
        let fraction = required > 0 ? min(1, elapsed / required) : 0
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.text.opacity(0.12))
                Capsule().fill(Theme.text).frame(width: geo.size.width * fraction)
            }
        }
        .frame(height: 4)
        .accessibilityHidden(true)
    }

    @State private var kept: [String] = []

    private func keep(_ passage: Passage) {
        guard let selected, passage.lines.indices.contains(selected) else { return }
        kept.append(passage.lines[selected])
        if pageIndex + 1 < passages.count {
            pageIndex += 1
            elapsed = 0
            endHeld = 0
            endVisible = false
            self.selected = nil
        } else if demo {
            onDemoDone?(true)
        } else {
            model.completeReading(kept: kept)
        }
    }
}

struct SpokenView: View {
    @EnvironmentObject private var model: AppModel
    @StateObject private var speech = SpeechSession()
    @State private var notice: String?

    var body: some View {
        InkScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Image(systemName: "waveform")
                        .font(.title2)
                        .foregroundStyle(Theme.accentText)
                        .frame(width: 64, height: 64)
                        .background(Theme.surface, in: Circle())
                    Text(Copy.spokenTitle)
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    Text(Copy.spokenLead)
                    Text(Copy.spokenEnglish)
                        .foregroundStyle(Theme.muted)
                    progress
                    Text(Copy.silenceNote)
                        .font(.footnote)
                        .foregroundStyle(Theme.muted)
                    if !speech.transcript.isEmpty {
                        Text(Copy.heardHere)
                            .font(.caption.monospaced())
                            .foregroundStyle(Theme.accentText)
                        Text(speech.transcript)
                            .font(.body)
                    }
                    if let notice {
                        Text(notice).foregroundStyle(Theme.accentText)
                    }
                    phaseMessage
                    if speech.phase == .listening {
                        Button(Copy.stopSpeaking) {
                            Task { await finish(force: true) }
                        }
                        .buttonStyle(QuietButton())
                    } else {
                        Button(Copy.startSpeaking) {
                            notice = nil
                            Task { await speech.start() }
                        }
                        .buttonStyle(SignalButton())
                    }
                    Button(Copy.openFive) {
                        Task { await finish(force: false) }
                    }
                    .buttonStyle(SignalButton())
                    .disabled(!canOpen)
                    Button(Copy.turnBack) { model.turnBack() }
                        .buttonStyle(.plain)
                        .foregroundStyle(Theme.muted)
                }
                .padding(24)
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear { model.suspendReload = true }
        .onDisappear {
            model.suspendReload = false
            Task { _ = await speech.stop() }
        }
    }

    private var canOpen: Bool {
        speech.speechSeconds >= TollConfig.spokenMinimumSeconds && IntentionParser.parse(speech.transcript) != nil
    }

    private var progress: some View {
        let fraction = min(1, speech.speechSeconds / TollConfig.spokenMinimumSeconds)
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.line)
                Capsule().fill(Theme.accent).frame(width: geo.size.width * fraction)
            }
        }
        .frame(height: 4)
        .accessibilityLabel(Copy.silenceNote)
    }

    @ViewBuilder
    private var phaseMessage: some View {
        switch speech.phase {
        case .preparing:
            Text(Copy.modelSaving).foregroundStyle(Theme.muted)
        case .denied:
            Text(Copy.micDenied)
        case .unavailable:
            Text(Copy.speechUnavailable)
        case .failed(let text):
            Text(text)
        case .idle, .listening:
            EmptyView()
        }
    }

    private func finish(force: Bool) async {
        let outcome = await speech.stop()
        if !force && outcome.speechSeconds < TollConfig.spokenMinimumSeconds {
            notice = Copy.aLittleLonger
            return
        }
        if let message = model.completeSpoken(transcript: outcome.transcript, speechSeconds: outcome.speechSeconds) {
            notice = message
        }
    }
}

struct AfterOpenView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        InkScreen {
            VStack(alignment: .leading, spacing: 18) {
                Text(Copy.gateOpen(minutes: model.lastGrantMinutes))
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                Text(Copy.gateCloses)
                    .foregroundStyle(Theme.muted)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(Copy.goTo)
                    TokenLabel(token: model.lastGrantToken, fallback: model.lastGrantName)
                    Text(Copy.fromHome)
                }
                .font(.title3)
                Spacer()
                Button(Copy.done) { model.routes.removeAll() }
                    .buttonStyle(SignalButton())
            }
            .padding(24)
        }
        .navigationBarBackButtonHidden(true)
    }
}
