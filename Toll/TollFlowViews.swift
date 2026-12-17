import SwiftUI
import TollKit

struct TollChoiceView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dynamicTypeSize) private var typeSize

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

    /// The gate: the booth window, the price on an LED sign, two payment lanes and a free U-turn.
    private var halves: some View {
        let mood = ClerkMood.atGate(pages: pages)
        return NightScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(spacing: -4) {
                        BoothRoof(height: 28)
                            .padding(.horizontal, -8)
                        BoothWindow(mood: mood, height: 232)
                    }
                    .overlay(alignment: .topTrailing) {
                        ClerkBubble(text: Copy.clerkSays(crossing == 1 ? .fresh : mood))
                            .frame(maxWidth: 150, alignment: .trailing)
                            .offset(x: -10, y: 40)
                            .accessibilityHidden(true)
                    }
                    LEDPanel {
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 0) {
                                LEDText(text: Copy.ledToll, size: 15, color: Night.mute, fixed: true)
                                LEDText(text: Copy.ledPages(pages), size: 44, fixed: true)
                            }
                            Spacer(minLength: 8)
                            VStack(alignment: .trailing, spacing: 0) {
                                LEDText(text: Copy.ledCrossing, size: 12, color: Night.mute, fixed: true)
                                LEDText(text: Copy.ledNumber(crossing), size: 22, color: Night.red, fixed: true)
                            }
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Copy.readPages(pages: pages))
                    }
                    HStack(spacing: 8) {
                        if let pending = model.snapshot.pending {
                            TokenLabel(token: pending.token, fallback: pending.displayName)
                                .font(.subheadline.weight(.semibold))
                        }
                        Text(Copy.waitingKicker)
                            .font(NightType.mono(12))
                            .foregroundStyle(Night.mute)
                    }
                    .padding(.top, 6)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(Copy.gateTitle)
                            .font(NightType.display(32, relativeTo: .largeTitle))
                        Text(Copy.gateCrossingLine(crossing))
                            .font(.subheadline)
                            .foregroundStyle(Night.mute)
                    }
                    lanes
                    Text(Copy.holdHint)
                        .font(.footnote)
                        .foregroundStyle(Night.mute)
                        .frame(maxWidth: .infinity)
                    Button { model.turnBack() } label: {
                        HStack(spacing: 8) {
                            Image(systemName: NightSymbol.uTurn)
                            Text(Copy.uTurn)
                            Text("\u{00B7} " + Copy.uTurnFree)
                                .foregroundStyle(Night.green)
                        }
                    }
                    .buttonStyle(GlassButton())
                    .accessibilityLabel(Copy.turnBack)
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 12)
            }
        }
    }

    @ViewBuilder
    private var lanes: some View {
        let read = LaneCard(
            title: Copy.laneRead,
            detail: Copy.laneReadDetail(pages),
            minutes: Copy.laneMinutes(TollConfig.readingPassMinutes),
            systemImage: "book",
            ground: Night.cream,
            ink: Night.ink,
            detailInk: Night.inkMute
        ) { model.beginReading() }
        let say = LaneCard(
            title: Copy.laneSay,
            detail: Copy.laneSayDetail,
            minutes: Copy.laneMinutes(TollConfig.spokenPassMinutes),
            systemImage: "mic",
            ground: Night.red,
            ink: .white,
            detailInk: Color.white.opacity(0.85)
        ) { model.beginSpoken() }
        if typeSize.isAccessibilitySize {
            VStack(spacing: 12) { read; say }
        } else {
            HStack(spacing: 10) { read; say }
        }
    }

    private var crossing: Int {
        model.snapshot.events.filter { $0.kind == "paid" && Calendar.current.isDateInToday($0.at) }.count + 1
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
        NightScreen(lamp: UnitPoint(x: 0.15, y: 0)) {
            if let current {
                VStack(alignment: .leading, spacing: 12) {
                    readingHeader(current)
                    if demo {
                        Text(Copy.demoKicker)
                            .font(.footnote)
                            .foregroundStyle(Night.mute)
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text(current.title)
                            .font(NightType.readTitle())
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
                            .foregroundStyle(Night.inkMute)
                    }
                    .foregroundStyle(Night.ink)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 20)
                    .background(Night.paper, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .shadow(color: .black.opacity(0.5), radius: 24, y: 18)
                    Button(selected == nil ? Copy.readingPickLine : (pageIndex + 1 == passages.count ? Copy.payTheToll : Copy.nextPage)) {
                        keep(current)
                    }
                    .buttonStyle(SignalRedButton())
                    .disabled(selected == nil)
                    Button {
                        if demo { onDemoDone?(false) } else { model.turnBack() }
                    } label: {
                        if demo {
                            Text(Copy.skipDemo)
                        } else {
                            Label(Copy.uTurn, systemImage: NightSymbol.uTurn)
                        }
                    }
                    .buttonStyle(.plain)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Night.mute)
                    .frame(maxWidth: .infinity, minHeight: 44)
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
            }
        }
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

    /// The clerk in a small booth, the page on an LED sign, and the barrier arm rising with the reading.
    private func readingHeader(_ current: Passage) -> some View {
        let total = max(1, passages.count)
        let required = ReadingMath.minimumSeconds(wordCount: current.wordCount)
        let page = required > 0 ? min(1, elapsed / required) : 1
        let done = (Double(pageIndex) + page) / Double(total)
        return HStack(alignment: .top, spacing: 14) {
            VStack(spacing: -3) {
                BoothRoof(height: 18)
                BoothWindow(mood: .bored, height: 96, fill: 0.86)
            }
            .frame(width: 104)
            ZStack(alignment: .bottomLeading) {
                BarrierArm(angle: -9 - 50 * done, length: 200)
                    .padding(.leading, 6)
                    .padding(.bottom, 6)
                    .animation(.easeOut(duration: 0.4), value: done)
                VStack(alignment: .leading, spacing: 6) {
                    LEDPanel {
                        VStack(alignment: .leading, spacing: 0) {
                            LEDText(text: Copy.ledPageOf(pageIndex + 1, total), size: 24, fixed: true)
                            LEDText(text: Copy.ledWords(current.wordCount), size: 12, color: Night.mute, fixed: true)
                        }
                    }
                    Spacer(minLength: 28)
                }
            }
            .frame(height: 118)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Copy.pageHeading(index: pageIndex + 1, total: total, words: current.wordCount))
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
            Text(line)
                .font(NightType.read())
                .lineSpacing(4)
                .padding(.horizontal, selected == index ? 6 : 0)
                .padding(.vertical, selected == index ? 2 : 0)
                .background(selected == index ? Night.amber.opacity(0.45) : .clear, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(open ? (selectable ? 1 : 0.5) : 1)
                .overlay(alignment: .bottomTrailing) {
                    if selected == index {
                        NightChip(text: Copy.receiptKept, ground: Night.ink, ink: Night.amber, systemImage: "checkmark")
                            .offset(y: 14)
                    }
                }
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
                Capsule().fill(Night.ink.opacity(0.12))
                Capsule().fill(Night.ink).frame(width: geo.size.width * fraction)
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
        NightScreen(lamp: UnitPoint(x: 0.8, y: 0.05)) {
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
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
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
                .background(Night.ground.opacity(0.92))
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
        NightScreen(lamp: UnitPoint(x: 0.5, y: 0.1)) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .bottom, spacing: 0) {
                        VStack(spacing: -4) {
                            BoothRoof(height: 22)
                            BoothWindow(mood: .calm, height: 168)
                        }
                        .frame(width: 204)
                        Spacer(minLength: 10)
                        VStack(spacing: 16) {
                            Circle()
                                .fill(Night.green)
                                .frame(width: 34, height: 34)
                                .shadow(color: Night.green, radius: 12)
                                .padding(16)
                                .background(Night.ledBack, in: Circle())
                                .accessibilityHidden(true)
                            BarrierArm(angle: -78, length: 150)
                                .frame(width: 30, height: 120, alignment: .bottomLeading)
                        }
                    }
                    receipt
                        .padding(.top, -4)
                    Text(Copy.gateCloses)
                        .font(.footnote)
                        .foregroundStyle(Night.mute)
                        .padding(.top, 18)
                    Button(Copy.done) { model.routes.removeAll() }
                        .buttonStyle(CreamButton())
                        .padding(.top, 12)
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 12)
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    /// The receipt the booth prints through the slot under the window.
    private var receipt: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(Copy.receiptBooth)
                Spacer()
                Text(Date().formatted(date: .omitted, time: .shortened))
            }
            .font(NightType.mono(11))
            .foregroundStyle(Night.inkMute)
            Text(Copy.tollPaid)
                .font(NightType.display(56, relativeTo: .largeTitle))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            DashedRule()
            VStack(spacing: 4) {
                row(Copy.receiptPaid, paidText)
                row(Copy.receiptBought, Copy.laneMinutes(model.lastGrantMinutes))
                if let closes {
                    row(Copy.receiptCloses, closes)
                }
            }
            if let line = pass?.keptLines.last {
                DashedRule()
                Text("\u{201C}\(line)\u{201D}")
                    .font(NightType.quote())
            } else if let intention = pass?.intention {
                DashedRule()
                Text("\u{201C}\(intention)\u{201D}")
                    .font(NightType.quote())
            }
            DashedRule()
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(Copy.goTo)
                TokenLabel(token: model.lastGrantToken, fallback: model.lastGrantName)
                Text(Copy.fromHome)
            }
            .font(.subheadline.weight(.semibold))
            if pass?.toll == "reading" {
                Text(Copy.earlyExitRule)
                    .font(.footnote)
                    .foregroundStyle(Night.inkMute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(Night.ink)
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Night.paper, in: TornEdge())
        .shadow(color: .black.opacity(0.5), radius: 20, y: 16)
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label.uppercased())
            Spacer()
            Text(value.uppercased()).font(NightType.monoBold(13))
        }
        .font(NightType.mono(13))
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


/// A receipt edge: straight top, saw-tooth bottom.
struct TornEdge: Shape {
    var tooth: CGFloat = 16

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - tooth / 2))
        let count = max(2, Int(rect.width / tooth))
        let step = rect.width / CGFloat(count)
        for index in stride(from: count, to: 0, by: -1) {
            let x = rect.minX + CGFloat(index) * step
            path.addLine(to: CGPoint(x: x - step / 2, y: rect.maxY))
            path.addLine(to: CGPoint(x: x - step, y: rect.maxY - tooth / 2))
        }
        path.closeSubpath()
        return path
    }
}

struct DashedRule: View {
    var body: some View {
        Line()
            .stroke(Night.ink.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
            .frame(height: 2)
            .accessibilityHidden(true)
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            return path
        }
    }
}
