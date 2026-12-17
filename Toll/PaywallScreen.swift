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
    /// Set when the person answered the scrolling question in onboarding.
    var headline: String? = nil
    /// Days a year from the scrolling question. The big figure on the screen.
    var days: Int? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        PaperScreen {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header
                    offer
                    if content.showsTrialTimeline, let timeline = content.timeline {
                        weekTimeline(timeline)
                    }
                    monthlyLink
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 12)
                .animation(nil, value: content.showsTrialTimeline)
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("paywall-screen")
            .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
            .overlay(alignment: .topTrailing) { closeButton }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker(text: Copy.paywallKicker)
            GiantText(text: days.map { "\($0)" } ?? Copy.paywallFreeBig, size: 190)
                .compact(height: 160)
                .accessibilityHidden(true)
            Text(days == nil ? Copy.paywallFreeLine : Copy.paywallDaysLine)
                .font(Fonts.display(28, relativeTo: .title))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .trailing) {
            ClerkView(mood: .fresh, size: 150)
                .offset(x: 52, y: -20)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(headline ?? Copy.paywallTitle)
    }

    @ViewBuilder
    private var offer: some View {
        if content.loading {
            ProgressView()
                .tint(Theme.text)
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
        } else if let annual = content.annual {
            let selected = selection == .annual
            Button {
                guard selection != .annual else { return }
                selection = .annual
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(annual.footnote ?? annual.price)
                        .font(Fonts.display(24, relativeTo: .title2))
                        .foregroundStyle(Night.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        if let equivalent = annual.equivalent {
                            Text(equivalent)
                                .font(Fonts.medium(16))
                                .foregroundStyle(Night.inkMute)
                        }
                        if let percent = annual.savePercent {
                            Text(Copy.saveBadge(percent))
                                .font(Fonts.strong(12, relativeTo: .caption))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Night.red, in: Capsule())
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Night.cream, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .opacity(selected ? 1 : 0.55)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(annual.accessibility + (selected ? ", selected" : ""))
            .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
            .accessibilityIdentifier("paywall-plan-annual")
            .sensoryFeedback(.selection, trigger: selected)
        }
    }

    @ViewBuilder
    private var monthlyLink: some View {
        if !content.loading, let monthly = content.monthly {
            let selected = selection == .monthly
            Button {
                selection = selected && content.annual != nil ? .annual : .monthly
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selected ? Copy.monthlyChosen(price: monthly.price) : Copy.orMonthly(price: monthly.price))
                        .font(Fonts.strong(16))
                        .underline(!selected)
                    if selected && content.annual != nil {
                        Text(Copy.backToYearly)
                            .font(Fonts.medium(15))
                            .underline()
                    }
                }
                .foregroundStyle(Theme.text)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(monthly.accessibility + (selected ? ", selected" : ""))
            .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
            .accessibilityIdentifier("paywall-plan-monthly")
        }
    }

    private func weekTimeline(_ timeline: PaywallTimeline) -> some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
        return VStack(alignment: .leading, spacing: 8) {
            if !stacked {
                HStack(spacing: 0) {
                    Circle().fill(Theme.text).frame(width: 12, height: 12)
                    Rectangle().fill(Theme.text).frame(height: 3)
                    Circle().fill(Theme.surface).frame(width: 12, height: 12).overlay(Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
                    Rectangle().fill(Theme.text).frame(height: 3)
                    Circle().fill(Theme.accent).frame(width: 12, height: 12).overlay(Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
                }
                .accessibilityHidden(true)
            }
            layout {
                timelineStop(title: Copy.timelineToday, detail: Copy.noPaymentToday, alignment: .leading)
                timelineStop(title: timeline.reminderTitle, detail: Copy.timelineReminder, alignment: stacked ? .leading : .center)
                timelineStop(title: timeline.chargeTitle, detail: timeline.chargeDetail, alignment: stacked ? .leading : .trailing)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("paywall-timeline")
    }

    private func timelineStop(title: String, detail: String, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 1) {
            Text(title)
                .font(Fonts.strong(14, relativeTo: .footnote))
            Text(detail)
                .font(.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(alignment == .leading ? .leading : alignment == .center ? .center : .trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: alignment == .leading ? .leading : alignment == .center ? .center : .trailing)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Theme.text)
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
            Button(action: onStart) {
                Group {
                    if purchasing {
                        ProgressView().tint(.white)
                    } else {
                        Text(content.cta)
                            .font(Fonts.strong(18))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Night.red, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .opacity(content.ctaEnabled && !purchasing ? 1 : 0.45)
            }
            .buttonStyle(.plain)
            .disabled(!content.ctaEnabled || purchasing)
            .accessibilityIdentifier("paywall-cta")
            Text(content.legal)
                .font(.caption)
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
            .font(.footnote)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 2)
        .frame(maxWidth: .infinity)
        .background(Theme.ground)
        .animation(.easeInOut(duration: 0.2), value: content.cta)
        .animation(.easeInOut(duration: 0.2), value: content.legal)
        .animation(.easeInOut(duration: 0.2), value: content.assurance)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.plain)
            .foregroundStyle(Theme.text)
            .frame(minHeight: 44)
    }
}
