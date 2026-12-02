import SwiftUI
import TollKit

enum PaywallSelection: String, Equatable {
    case annual
    case monthly
}

struct PaywallPlanCard: Equatable {
    var name: String
    var cadence: String
    var price: String
    var caption: String
    var equivalent: String?
    var footnote: String?
    var savePercent: Int?
    var accessibility: String
}

struct PaywallTimeline: Equatable {
    var reminderTitle: String
    var reminderDetail: String
    var chargeTitle: String
    var chargeDetail: String
}

struct PaywallContent: Equatable {
    var annual: PaywallPlanCard?
    var monthly: PaywallPlanCard?
    var selection: PaywallSelection
    var showsTrialTimeline: Bool
    var timeline: PaywallTimeline?
    var todayDetail: String?
    var assurance: String?
    var cta: String
    var ctaEnabled: Bool
    var legal: String
    var loading: Bool

    static func fixture(
        selection: PaywallSelection,
        yearly: String,
        yearlyMonth: String,
        monthly: String,
        save: Int,
        now: Date,
        notificationsAllowed: Bool
    ) -> PaywallContent {
        let trial = Copy.trialThen(price: yearly)
        let annual = PaywallPlanCard(
            name: "Toll Annual",
            cadence: Copy.annualCadence,
            price: yearly,
            caption: Copy.perYearCaption,
            equivalent: Copy.perMonth(yearlyMonth),
            footnote: trial,
            savePercent: save,
            accessibility: "Toll Annual, \(yearly) a year, 7 days free"
        )
        let month = PaywallPlanCard(
            name: "Toll Monthly",
            cadence: Copy.monthlyCadence,
            price: monthly,
            caption: Copy.perMonthCaption,
            equivalent: nil,
            footnote: Copy.billedToday,
            savePercent: nil,
            accessibility: "Toll Monthly, \(monthly) a month"
        )
        let dates = PaywallDates(now: now)
        let reminder = notificationsAllowed
            ? Copy.remindBody
            : Copy.trialEndsNotice(on: dates.day7)
        let showsTrial = selection == .annual
        return PaywallContent(
            annual: annual,
            monthly: month,
            selection: selection,
            showsTrialTimeline: showsTrial,
            timeline: showsTrial
                ? PaywallTimeline(
                    reminderTitle: dates.day5,
                    reminderDetail: reminder,
                    chargeTitle: dates.day7,
                    chargeDetail: Copy.chargeOn(price: yearly)
                )
                : nil,
            todayDetail: showsTrial ? nil : Copy.chargedNow(price: monthly, every: "month"),
            assurance: showsTrial ? Copy.noPaymentToday : nil,
            cta: showsTrial ? Copy.startTrial : Copy.subscribeMonth(price: monthly),
            ctaEnabled: true,
            legal: showsTrial ? Copy.legalTrial(price: yearly) : Copy.legalMonth(price: monthly),
            loading: false
        )
    }
}

struct PaywallDates: Equatable {
    var day5: String
    var day7: String

    init(now: Date, calendar: Calendar = .current) {
        let style = Date.FormatStyle(date: .abbreviated, time: .omitted).locale(calendar.locale ?? .current)
        day5 = calendar.date(byAdding: .day, value: 5, to: now)?.formatted(style) ?? ""
        day7 = calendar.date(byAdding: .day, value: 7, to: now)?.formatted(style) ?? ""
    }
}

struct PaywallScreen: View {
    @Binding var selection: PaywallSelection
    var content: PaywallContent
    var purchasing: Bool
    var onStart: () -> Void
    var onClose: () -> Void
    var onRestore: () -> Void
    var onTerms: () -> Void
    var onPrivacy: () -> Void
    var onRetry: () -> Void

    var body: some View {
        GeometryReader { geo in
            let compact = geo.size.height < 700
            InkScreen {
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        header
                        if !compact { included }
                        plans
                        if content.showsTrialTimeline, let timeline = content.timeline {
                            weekTimeline(timeline)
                        } else if let detail = content.todayDetail {
                            todayBlock(detail)
                        }
                        if compact { included }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 4)
                    .padding(.bottom, 12)
                    .animation(.easeInOut(duration: 0.2), value: selection)
                }
                .scrollEdgeEffectStyle(.soft, for: .top)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("paywall-screen")
                .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
                .overlay(alignment: .topTrailing) { closeButton }
                .background(alignment: .top) { topFade }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            GateMark(side: 72)
            Text(Copy.paywallKicker)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.signal)
                .textCase(.uppercase)
                .tracking(1.1)
            Text(Copy.paywallTitle)
                .font(.system(size: 32, weight: .regular, design: .serif))
                .fixedSize(horizontal: false, vertical: true)
            Text(Copy.paywallSubtitle)
                .font(.system(size: 17))
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var included: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Copy.included)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.muted)
                .textCase(.uppercase)
                .tracking(1.1)
            valueRow(symbol: "book.closed", title: Copy.featureTollsTitle, detail: Copy.featureTollsBody)
            valueRow(symbol: "list.bullet.rectangle", title: Copy.featureLedgerTitle, detail: Copy.featureLedgerBody)
            valueRow(symbol: "square.grid.2x2", title: Copy.featureAppsTitle, detail: Copy.featureAppsBody)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func valueRow(symbol: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.signal)
                .frame(width: 26, height: 26)
                .background(Theme.ink, in: Circle())
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var plans: some View {
        if content.loading {
            ProgressView()
                .tint(Theme.paper)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
        } else if content.annual == nil && content.monthly == nil {
            VStack(alignment: .leading, spacing: 10) {
                Text(Copy.couldntLoadPrices)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
                Button(Copy.tryAgain, action: onRetry)
                    .buttonStyle(QuietButton())
            }
        } else {
            VStack(spacing: 10) {
                if let annual = content.annual {
                    planCard(annual, plan: .annual)
                }
                if let monthly = content.monthly {
                    planCard(monthly, plan: .monthly)
                }
            }
        }
    }

    private func planCard(_ card: PaywallPlanCard, plan: PaywallSelection) -> some View {
        let selected = selection == plan
        return Button {
            guard selection != plan else { return }
            selection = plan
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        radio(selected)
                        Text(card.name)
                            .font(.system(size: 17, weight: .semibold))
                    }
                    Text(card.cadence)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.muted)
                    Text(card.footnote ?? " ")
                        .font(.system(size: 13, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 32, alignment: .top)
                        .opacity(card.footnote == nil ? 0 : 1)
                        .accessibilityHidden(card.footnote == nil)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(card.price)
                        .font(.system(size: 24, weight: .regular, design: .serif))
                        .minimumScaleFactor(0.6)
                        .lineLimit(2)
                        .multilineTextAlignment(.trailing)
                    Text(card.caption)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.muted)
                    Text(card.equivalent ?? " ")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.trailing)
                        .frame(minHeight: 16, alignment: .top)
                        .opacity(card.equivalent == nil ? 0 : 1)
                        .accessibilityHidden(card.equivalent == nil)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 104, alignment: .top)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(selected ? Theme.signal : Theme.line, lineWidth: selected ? 2 : 1)
            )
            .overlay(alignment: .top) {
                if let percent = card.savePercent {
                    Text(Copy.saveBadge(percent))
                        .font(.system(size: 11, weight: .semibold))
                        .textCase(.uppercase)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Theme.signal, in: Capsule())
                        .offset(y: -10)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(card.accessibility + (selected ? ", selected" : ""))
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(plan == .annual ? "paywall-plan-annual" : "paywall-plan-monthly")
        .sensoryFeedback(.selection, trigger: selected)
    }

    private func radio(_ selected: Bool) -> some View {
        ZStack {
            Circle()
                .stroke(selected ? Theme.signal : Theme.muted, lineWidth: 1.5)
                .frame(width: 18, height: 18)
            if selected {
                Circle()
                    .fill(Theme.signal)
                    .frame(width: 10, height: 10)
            }
        }
        .accessibilityHidden(true)
    }

    private func weekTimeline(_ timeline: PaywallTimeline) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Copy.howFreeWeek)
                .font(.system(size: 15, weight: .semibold))
                .accessibilityIdentifier("paywall-timeline")
            timelineRow(symbol: "checkmark", title: Copy.gateBuilt, detail: Copy.gateBuiltBody, filled: true, continues: true)
            timelineRow(symbol: "lock.open", title: Copy.paywallToday, detail: Copy.todayNoCharge, filled: false, continues: true)
            timelineRow(symbol: "bell", title: timeline.reminderTitle, detail: timeline.reminderDetail, filled: false, continues: true)
            timelineRow(symbol: "creditcard", title: timeline.chargeTitle, detail: timeline.chargeDetail, filled: false, continues: false)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func timelineRow(symbol: String, title: String, detail: String, filled: Bool, continues: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                Image(systemName: filled ? "checkmark" : symbol)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(filled ? Theme.ink : Theme.paper)
                    .frame(width: 28, height: 28)
                    .background(filled ? Theme.paper : Theme.card, in: Circle())
                    .overlay(Circle().stroke(Theme.line, lineWidth: filled ? 0 : 1))
                if continues {
                    Rectangle()
                        .fill(Theme.line)
                        .frame(width: 1, height: 22)
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 15, weight: .semibold))
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, continues ? 4 : 0)
        }
    }

    private func todayBlock(_ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Copy.paywallToday).font(.system(size: 15, weight: .semibold))
            Text(detail)
                .font(.system(size: 13))
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var topFade: some View {
        LinearGradient(
            colors: [Theme.ink, Theme.ink.opacity(0.88), Theme.ink.opacity(0)],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: 72)
        .frame(maxWidth: .infinity)
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Theme.paper)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.trailing, 8)
        .padding(.top, 2)
        .accessibilityLabel(Copy.notNow)
    }

    private var bottomBar: some View {
        VStack(spacing: 6) {
            if let assurance = content.assurance {
                Label(assurance, systemImage: "checkmark")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.paper)
            }
            Button(action: onStart) {
                Group {
                    if purchasing {
                        ProgressView().tint(Theme.ink)
                    } else {
                        Text(content.cta)
                            .font(.body.weight(.medium))
                    }
                }
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Theme.signal, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .opacity(content.ctaEnabled && !purchasing ? 1 : 0.45)
            }
            .buttonStyle(.plain)
            .disabled(!content.ctaEnabled || purchasing)
            .accessibilityIdentifier("paywall-cta")
            Text(content.legal)
                .font(.system(size: 12))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
            HStack(spacing: 8) {
                link(Copy.restore, action: onRestore)
                Text("·").foregroundStyle(Theme.muted)
                link(Copy.terms, action: onTerms)
                Text("·").foregroundStyle(Theme.muted)
                link(Copy.privacy, action: onPrivacy)
            }
            .font(.system(size: 13))
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 2)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .background(Theme.ink.opacity(0.82))
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.plain)
            .foregroundStyle(Theme.paper)
            .frame(minHeight: 44)
    }
}
