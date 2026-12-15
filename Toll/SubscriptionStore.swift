import Foundation
import StoreKit
import TollKit

enum AccessLevel: Equatable {
    case none
    case trial
    case subscribed
}

@MainActor
final class SubscriptionStore: ObservableObject {
    @Published var annualProduct: Product?
    @Published var monthlyProduct: Product?
    @Published var weeklyProduct: Product?
    @Published var selectedPlan: PaywallSelection = .annual
    @Published var level: AccessLevel = .none
    @Published var expiration: Date?
    @Published var introEligible = false
    @Published var message: String?
    @Published var loadFailed = false
    @Published var isLoading = true
    @Published var isPurchasing = false

    var product: Product? { annualProduct }
    /// The second card on the paywall. Weekly wins when both products exist,
    /// so the plan test is switched from App Store Connect, not from code.
    var shortProduct: Product? { weeklyProduct ?? monthlyProduct }
    var shortIsWeekly: Bool { weeklyProduct != nil }
    var shortPlanName: String { shortIsWeekly ? "weekly" : "monthly" }
    var isEntitled: Bool { level != .none }
    var priceText: String { annualProduct?.displayPrice ?? TollConfig.priceFallback }

    func paywallContent(notificationsAllowed: Bool, now: Date = Date()) -> PaywallContent {
        if isLoading {
            return PaywallContent(
                annual: nil,
                monthly: nil,
                selection: selectedPlan,
                showsTrialTimeline: false,
                timeline: nil,
                assurance: nil,
                cta: Copy.startTrial,
                ctaEnabled: false,
                legal: " ",
                loading: true
            )
        }
        let weekly = shortIsWeekly
        let annualCard = annualProduct.map { Self.annualCard($0, short: shortProduct, periodsPerYear: weekly ? 52 : 12, trial: introEligible) }
        let monthlyCard = shortProduct.map { weekly ? Self.weeklyCard($0) : Self.monthlyCard($0) }
        let yearlyTrial = selectedPlan == .annual && introEligible && annualProduct != nil
        let price = (selectedPlan == .monthly ? shortProduct : annualProduct)?.displayPrice ?? ""
        let dates = PaywallDates(now: now)
        let timeline: PaywallTimeline? = yearlyTrial
            ? PaywallTimeline(
                reminderTitle: dates.day5,
                reminderDetail: notificationsAllowed ? Copy.remindBody : Copy.trialEndsNotice(on: dates.day7),
                chargeTitle: dates.day7,
                chargeDetail: Copy.chargeOn(price: price)
            )
            : nil
        let cta: String
        let legal: String
        if annualProduct == nil && shortProduct == nil {
            cta = Copy.startTrial
            legal = Copy.couldntLoadPrices
        } else if yearlyTrial {
            cta = Copy.startTrial
            legal = Copy.legalTrial(price: price)
        } else if selectedPlan == .monthly {
            cta = weekly ? Copy.subscribeWeek(price: price) : Copy.subscribeMonth(price: price)
            legal = weekly ? Copy.legalWeek(price: price) : Copy.legalMonth(price: price)
        } else {
            cta = Copy.subscribe(price: price)
            legal = Copy.legalYear(price: price)
        }
        return PaywallContent(
            annual: annualCard,
            monthly: monthlyCard,
            selection: selectedPlan,
            showsTrialTimeline: yearlyTrial,
            timeline: timeline,
            assurance: yearlyTrial ? Copy.noPaymentToday : nil,
            cta: cta,
            ctaEnabled: annualProduct != nil || shortProduct != nil,
            legal: legal,
            loading: false
        )
    }

    private static func annualCard(_ product: Product, short: Product?, periodsPerYear: Int, trial: Bool) -> PaywallPlanCard {
        let equivalent = (product.price / Decimal(12)).formatted(product.priceFormatStyle)
        let save = short.flatMap { PaywallMath.savePercent(annual: product.price, short: $0.price, periodsPerYear: periodsPerYear) }
        let trialLine = trial ? Copy.trialThen(price: product.displayPrice) : nil
        var access = "\(product.displayName), \(product.displayPrice) a year"
        if trial { access += ", 7 days free" }
        return PaywallPlanCard(
            name: product.displayName,
            cadence: Copy.annualCadence,
            price: product.displayPrice,
            caption: Copy.perYearCaption,
            equivalent: Copy.perMonth(equivalent),
            footnote: trialLine,
            savePercent: save,
            accessibility: access
        )
    }

    private static func monthlyCard(_ product: Product) -> PaywallPlanCard {
        PaywallPlanCard(
            name: product.displayName,
            cadence: Copy.monthlyCadence,
            price: product.displayPrice,
            caption: Copy.perMonthCaption,
            equivalent: nil,
            footnote: Copy.billedToday,
            savePercent: nil,
            accessibility: "\(product.displayName), \(product.displayPrice) a month"
        )
    }

    private static func weeklyCard(_ product: Product) -> PaywallPlanCard {
        PaywallPlanCard(
            name: product.displayName,
            cadence: Copy.weeklyCadence,
            price: product.displayPrice,
            caption: Copy.perWeekCaption,
            equivalent: nil,
            footnote: Copy.billedToday,
            savePercent: nil,
            accessibility: "\(product.displayName), \(product.displayPrice) a week"
        )
    }

    private var listening = false

    func refresh() async {
        do {
            let products = try await Product.products(for: TollConfig.subscriptionProductIDs)
            annualProduct = products.first { $0.id == TollConfig.annualProductID }
            monthlyProduct = products.first { $0.id == TollConfig.monthlyProductID }
            weeklyProduct = products.first { $0.id == TollConfig.weeklyProductID }
            loadFailed = annualProduct == nil && shortProduct == nil
            if annualProduct == nil, shortProduct != nil {
                selectedPlan = .monthly
            }
            if let subscription = annualProduct?.subscription {
                introEligible = await subscription.isEligibleForIntroOffer
            } else {
                introEligible = false
            }
        } catch {
            annualProduct = nil
            monthlyProduct = nil
            weeklyProduct = nil
            introEligible = false
            loadFailed = true
            DiagnosticLog.append("product load failed", subsystem: "store")
        }
        isLoading = false

        var found: Transaction?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard TollConfig.subscriptionProductIDs.contains(transaction.productID) else { continue }
            guard transaction.revocationDate == nil else { continue }
            if let expiration = transaction.expirationDate, expiration < Date() { continue }
            found = transaction
        }
        if let found {
            expiration = found.expirationDate
            level = found.offer?.type == .introductory ? .trial : .subscribed
        } else {
            expiration = nil
            level = .none
        }
    }

    func listen() async {
        guard !listening else { return }
        listening = true
        defer { listening = false }
        for await update in Transaction.updates {
            if case .verified(let transaction) = update {
                await transaction.finish()
            }
            await refresh()
        }
    }

    func purchase() async -> Bool {
        message = nil
        let product = selectedPlan == .monthly ? shortProduct : annualProduct
        guard let product else {
            message = Copy.couldntLoadPrices
            return false
        }
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await transaction.finish()
                    await refresh()
                    return isEntitled
                case .unverified:
                    message = Copy.purchaseUnverified
                    return false
                }
            case .userCancelled:
                return false
            case .pending:
                message = Copy.subscriptionWaiting
                return false
            @unknown default:
                return false
            }
        } catch {
            message = error.localizedDescription
            DiagnosticLog.append("purchase failed", subsystem: "store")
            return false
        }
    }

    func restore() async {
        message = nil
        do {
            try await AppStore.sync()
            await refresh()
            message = isEntitled ? Copy.restored : Copy.nothingToRestore
        } catch {
            message = error.localizedDescription
        }
    }
}
