// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import StoreKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б924f2c51396f8c00e2db6519_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("StoreKit.AppStore.presentMerchandising(AppStoreMerchandisingKind,from:AppKit.NSWindow) async throws", "AppStoreMerchandisingKind.PresentationResult", "{ try await AppStore.presentMerchandising($0, from: $1) } as @Sendable (AppStoreMerchandisingKind, AppKit.NSWindow) async throws -> AppStoreMerchandisingKind.PresentationResult", { try await AppStore.presentMerchandising($0, from: $1) } as @Sendable (AppStoreMerchandisingKind, AppKit.NSWindow) async throws -> AppStoreMerchandisingKind.PresentationResult, зависимости: ["AppKit"])
        добавитьОжидание("StoreKit.AppStore.presentMultiSeatDataSharingConsentSheet(from:AppKit.NSWindow,originalTransactionID:UInt64) async throws", "Void", "{ try await AppStore.presentMultiSeatDataSharingConsentSheet(from: $0, originalTransactionID: $1) } as @Sendable (AppKit.NSWindow, UInt64) async throws -> Void", { try await AppStore.presentMultiSeatDataSharingConsentSheet(from: $0, originalTransactionID: $1) } as @Sendable (AppKit.NSWindow, UInt64) async throws -> Void, зависимости: ["AppKit"])
        добавитьОжидание("StoreKit.AppStore.presentMultiSeatInvitationSheet(from:AppKit.NSWindow,originalTransactionID:UInt64) async throws", "Void", "{ try await AppStore.presentMultiSeatInvitationSheet(from: $0, originalTransactionID: $1) } as @Sendable (AppKit.NSWindow, UInt64) async throws -> Void", { try await AppStore.presentMultiSeatInvitationSheet(from: $0, originalTransactionID: $1) } as @Sendable (AppKit.NSWindow, UInt64) async throws -> Void, зависимости: ["AppKit"])
        добавить("StoreKit.AppStore.requestReview(in:AppKit.NSViewController)", "Void", "{ AppStore.requestReview(in: $0) } as @MainActor @Sendable (AppKit.NSViewController) -> Void", { AppStore.requestReview(in: $0) } as @MainActor @Sendable (AppKit.NSViewController) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавитьОжидание("StoreKit.AppStore.showManageSubscriptions(from:AppKit.NSWindow) async throws", "Void", "{ try await AppStore.showManageSubscriptions(from: $0) } as @Sendable (AppKit.NSWindow) async throws -> Void", { try await AppStore.showManageSubscriptions(from: $0) } as @Sendable (AppKit.NSWindow) async throws -> Void, зависимости: ["AppKit"])
        добавитьОжидание("StoreKit.AppStore.showManageSubscriptions(from:AppKit.NSWindow,subscriptionGroupID:String) async throws", "Void", "{ try await AppStore.showManageSubscriptions(from: $0, subscriptionGroupID: $1) } as @Sendable (AppKit.NSWindow, String) async throws -> Void", { try await AppStore.showManageSubscriptions(from: $0, subscriptionGroupID: $1) } as @Sendable (AppKit.NSWindow, String) async throws -> Void, зависимости: ["AppKit"])
        добавитьОжидание("StoreKit.Product.purchase(Product,AppKit.NSWindow,Set<Product.PurchaseOption>) async throws", "Product.PurchaseResult", "{ try await $0.purchase(confirmIn: $1, options: $2) } as @Sendable (Product, AppKit.NSWindow, Set<Product.PurchaseOption>) async throws -> Product.PurchaseResult", { try await $0.purchase(confirmIn: $1, options: $2) } as @Sendable (Product, AppKit.NSWindow, Set<Product.PurchaseOption>) async throws -> Product.PurchaseResult, зависимости: ["AppKit"])
        добавитьОжидание("StoreKit.Transaction.beginRefundRequest(Transaction,AppKit.NSViewController) async throws", "Transaction.RefundRequestStatus", "{ try await $0.beginRefundRequest(in: $1) } as @Sendable (Transaction, AppKit.NSViewController) async throws -> Transaction.RefundRequestStatus", { try await $0.beginRefundRequest(in: $1) } as @Sendable (Transaction, AppKit.NSViewController) async throws -> Transaction.RefundRequestStatus, зависимости: ["AppKit"])
        добавитьОжидание("StoreKit.Transaction.beginRefundRequest(for:UInt64,in:AppKit.NSViewController) async throws", "Transaction.RefundRequestStatus", "{ try await Transaction.beginRefundRequest(for: $0, in: $1) } as @Sendable (UInt64, AppKit.NSViewController) async throws -> Transaction.RefundRequestStatus", { try await Transaction.beginRefundRequest(for: $0, in: $1) } as @Sendable (UInt64, AppKit.NSViewController) async throws -> Transaction.RefundRequestStatus, зависимости: ["AppKit"])
    }
}
#endif
