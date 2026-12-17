import SwiftUI
import TollKit

struct TollChoiceView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        Group {
            if model.snapshot.shieldsLive {
                halves
            } else {
                notBuilt
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    /// The gate as two halves of the screen: read on top, say why below, the clerk on the barrier between them.
    private var halves: some View {
        ZStack {
            VStack(spacing: 0) {
                Button { model.beginReading() } label: {
                    half(word: Copy.gateRead, line: Copy.gateReadLine(pages: pages), ground: Theme.ground, alignment: .bottomLeading, inset: EdgeInsets(top: 0, leading: 26, bottom: 84, trailing: 150))
                }
                .accessibilityLabel(Copy.readPages(pages: pages))
                .accessibilityHint(Copy.readDetail(words: words))
                Button { model.beginSpoken() } label: {
                    half(word: Copy.gateSay, line: Copy.gateSayLine, ground: Theme.accent, alignment: .topLeading, inset: EdgeInsets(top: 62, leading: 26, bottom: 70, trailing: 26))
                }
                .accessibilityLabel(Copy.sayWhy)
                .accessibilityHint(Copy.sayDetail)
            }
            .buttonStyle(.plain)
            .ignoresSafeArea()
            VStack(spacing: -22) {
                ClerkView(mood: ClerkMood.atGate(pages: pages), size: 150)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 18)
                BarrierView(height: 30)
            }
            .offset(y: -56)
            .allowsHitTesting(false)
            .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    if let pending = model.snapshot.pending {
                        TokenLabel(token: pending.token, fallback: pending.displayName)
                            .font(.body.weight(.semibold))
                    }
                    Text(Copy.waitingKicker)
                        .font(.caption.monospaced())
                        .foregroundStyle(Theme.muted)
                }
                Spacer()
                Button(Copy.turnBack) { model.turnBack() }
                    .font(Fonts.strong(17))
                    .foregroundStyle(Theme.ground)
                    .padding(.horizontal, 22)
                    .frame(minHeight: 44)
                    .background(Theme.text, in: Capsule())
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 8)
        }
        .foregroundStyle(Theme.text)
        .preferredColorScheme(.light)
    }

    private func half(word: String, line: String, ground: Color, alignment: Alignment, inset: EdgeInsets) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            GiantText(text: word, size: 92)
                .compact(height: 88)
            Text(line)
                .font(Fonts.strong(22))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(inset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
        .background(ground)
        .contentShape(Rectangle())
    }

    /// Before the gate is live: the old plain layout, with the way to the paywall.
    private var notBuilt: some View {
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    GateScene(mood: ClerkMood.atGate(pages: pages), size: 170)
                    Text(Copy.homeGateBuilt)
                        .font(Typo.title)
                    Text(Copy.homeGateBuiltBody)
                        .foregroundStyle(Theme.muted)
                    Button(Copy.startTrial) { model.setStage("paywall") }
                        .buttonStyle(InkButton())
                    Button(Copy.turnBack) { model.turnBack() }
                        .buttonStyle(.plain)
                        .foregroundStyle(Theme.muted)
                        .padding(.top, 8)
                }
                .padding(24)
            }
        }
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
            if let current {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 2) {
                        if demo {
                            Text(Copy.demoKicker)
                                .font(.footnote)
                                .foregroundStyle(Theme.muted)
                        }
                        HStack(alignment: .lastTextBaseline, spacing: 12) {
                            GiantText(text: "\(pageIndex + 1)", size: 110, color: Theme.text)
                                .compact(height: 92)
                            VStack(alignment: .leading, spacing: 0) {
                                Text(Copy.readingOf(total: passages.count))
                                    .font(Fonts.display(26, relativeTo: .title2))
                                    .foregroundStyle(Theme.text)
                                Text(Copy.wordsCount(current.wordCount))
                                    .font(.caption.monospaced())
                                    .foregroundStyle(Theme.muted)
                            }
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Copy.pageHeading(index: pageIndex + 1, total: passages.count, words: current.wordCount))
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.ground.ignoresSafeArea(edges: .top))
                    .overlay(alignment: .bottom) { Rectangle().fill(Theme.text).frame(height: 3) }
                    .overlay(alignment: .bottomTrailing) {
                        ClerkView(mood: .bored, size: 110)
                            .offset(x: 26, y: 8)
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        Text(current.title)
                            .font(.system(.title2, design: .serif).weight(.bold))
                        ScrollView {
                            VStack(alignment: .leading, spacing: 14) {
                                ForEach(Array(current.lines.enumerated()), id: \.offset) { index, line in
                                    lineView(index: index, line: line, count: current.lines.count)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        progress(required: ReadingMath.minimumSeconds(wordCount: current.wordCount))
                        Text(linesOpen(current) ? Copy.linesOpen : Copy.linesClosed)
                            .font(.footnote)
                            .foregroundStyle(Theme.muted)
                        Button(selected == nil ? Copy.readingPickLine : (pageIndex + 1 == passages.count ? Copy.payTheToll : Copy.keepLine)) {
                            keep(current)
                        }
                        .buttonStyle(InkButton())
                        .disabled(selected == nil)
                        Button(demo ? Copy.skipDemo : Copy.turnBack) {
                            if demo { onDemoDone?(false) } else { model.turnBack() }
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 18)
                    .padding(.bottom, 8)
                }
                .foregroundStyle(Theme.text)
            }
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
                    if selected != index { Feedback.play(.kept) }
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
                .opacity(open ? (selectable ? 1 : 0.5) : 1)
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
            Feedback.play(.page)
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
        PaperScreen(ground: Theme.accent) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Kicker(text: Copy.spokenTitle, color: Theme.text)
                    GiantText(text: Copy.clock(seconds: Int(speech.speechSeconds)), size: 128)
                        .compact(height: 112)
                        .contentTransition(.numericText(value: speech.speechSeconds))
                        .accessibilityLabel(Copy.silenceNote)
                    Text(Copy.spokenOf(seconds: Int(TollConfig.spokenMinimumSeconds)) + " " + Copy.spokenAsk)
                        .font(Fonts.display(26, relativeTo: .title2))
                        .fixedSize(horizontal: false, vertical: true)
                    progress
                    if !speech.transcript.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Copy.heardHere)
                                .font(.caption.monospaced())
                                .foregroundStyle(Theme.muted)
                            Text(speech.transcript)
                                .font(Fonts.strong(20))
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Theme.text, lineWidth: 3))
                    }
                    Text(Copy.silenceNote + " " + Copy.spokenEnglish)
                        .font(.footnote)
                        .fixedSize(horizontal: false, vertical: true)
                    if let notice {
                        Text(notice)
                            .font(.body.weight(.semibold))
                    }
                    phaseMessage
                }
                .padding(24)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 10) {
                        if speech.phase == .listening {
                            Button(Copy.stopSpeaking) {
                                Task { await finish(force: true) }
                            }
                            .buttonStyle(InkButton())
                        } else {
                            Button(Copy.startSpeaking) {
                                notice = nil
                                Feedback.micBusy = true
                                Task { await speech.start() }
                            }
                            .buttonStyle(InkButton())
                        }
                        Button(Copy.openFive) {
                            Task { await finish(force: false) }
                        }
                        .buttonStyle(InkButton())
                        .disabled(!canOpen)
                        Button(Copy.turnBack) { model.turnBack() }
                            .buttonStyle(.plain)
                            .frame(maxWidth: .infinity, minHeight: 44)
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 4)
                .background(Theme.accent)
            }
        }
        .overlay(alignment: .topTrailing) {
            ClerkView(mood: .sigh, size: 120)
                .offset(x: 34, y: 4)
        }
        .navigationBarBackButtonHidden(true)
        .onAppear { model.suspendReload = true }
        .onDisappear {
            model.suspendReload = false
            Feedback.micBusy = false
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
        Feedback.micBusy = false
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
        SplitScreen {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    Kicker(text: Copy.tollPaid)
                    TokenLabel(token: model.lastGrantToken, fallback: model.lastGrantName)
                        .font(.footnote.weight(.semibold))
                }
                GiantText(text: "\(model.lastGrantMinutes)", size: 300)
                    .compact(height: 250)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .bottomTrailing) {
                        ClerkView(mood: .calm, size: 160)
                            .offset(x: 50, y: 6)
                    }
                Text(Copy.minutesWord(model.lastGrantMinutes))
                    .font(Fonts.display(38, relativeTo: .title))
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 22)
        } sheet: {
            SheetRow(label: Copy.receiptPaid, value: paidText)
            if let closes {
                SheetRow(label: Copy.receiptCloses, value: closes)
            }
            if let line = pass?.keptLines.last {
                Kicker(text: Copy.receiptKept, color: Theme.mutedOnDark)
                Text(line)
                    .font(Typo.quote)
            } else if let intention = pass?.intention {
                Kicker(text: Copy.receiptSaid, color: Theme.mutedOnDark)
                Text(intention)
                    .font(Typo.quote)
            } else {
                Text(Copy.gateCloses)
                    .foregroundStyle(Theme.mutedOnDark)
            }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(Copy.goTo)
                TokenLabel(token: model.lastGrantToken, fallback: model.lastGrantName)
                Text(Copy.fromHome)
            }
            .font(.body.weight(.medium))
            if pass?.toll == "reading" {
                Text(Copy.earlyExitRule)
                    .font(.footnote)
                    .foregroundStyle(Theme.mutedOnDark)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 12)
            Button(Copy.done) { model.routes.removeAll() }
                .buttonStyle(SunButton())
        }
        .navigationBarBackButtonHidden(true)
    }

    private var pass: PassRecord? { model.snapshot.passes.last }

    private var paidText: String {
        guard let pass, pass.toll == "reading" else { return Copy.oneSentence }
        return Copy.pagesShort(pass.pagesCharged ?? 1)
    }

    private var closes: String? {
        pass?.endsAt.formatted(date: .omitted, time: .shortened)
    }
}
