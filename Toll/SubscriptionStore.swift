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
    @Published var product: Product?
    @Published var level: AccessLevel = .none
    @Published var expiration: Date?
    @Published var introEligible = true
    @Published var message: String?
    @Published var loadFailed = false

    var isEntitled: Bool { level != .none }

    var priceText: String { product?.displayPrice ?? TollConfig.priceFallback }

    /// Localized yearly price divided by 12, using StoreKit's currency format.
    var monthlyText: String {
        guard let product else { return "$3.33" }
        let monthly = product.price / Decimal(12)
        return monthly.formatted(product.priceFormatStyle)
    }

    private var listening = false

    func refresh() async {
        do {
            let products = try await Product.products(for: [TollConfig.annualProductID])
            product = products.first
            loadFailed = product == nil
            if let subscription = product?.subscription {
                introEligible = await subscription.isEligibleForIntroOffer
            }
        } catch {
            product = nil
            loadFailed = true
            DiagnosticLog.append("product load failed", subsystem: "store")
        }

        var found: Transaction?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard transaction.productID == TollConfig.annualProductID else { continue }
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
        guard let product else {
            message = Copy.productMissing
            return false
        }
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
            if !isEntitled {
                message = Copy.restoreEmpty
            }
        } catch {
            message = error.localizedDescription
        }
    }
}
