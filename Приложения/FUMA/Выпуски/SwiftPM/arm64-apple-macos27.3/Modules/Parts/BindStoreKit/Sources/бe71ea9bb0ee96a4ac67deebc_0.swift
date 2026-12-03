// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import StoreKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe71ea9bb0ee96a4ac67deebc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("StoreKit.AppStoreMerchandisingKind.PresentationResult.dismissed()", "AppStoreMerchandisingKind.PresentationResult", "{ AppStoreMerchandisingKind.PresentationResult.dismissed } as @Sendable () -> AppStoreMerchandisingKind.PresentationResult", { AppStoreMerchandisingKind.PresentationResult.dismissed } as @Sendable () -> AppStoreMerchandisingKind.PresentationResult)
        добавить("StoreKit.AppStoreMerchandisingKind.PresentationResult.purchaseCompleted(Product.PurchaseResult)", "AppStoreMerchandisingKind.PresentationResult", "{ AppStoreMerchandisingKind.PresentationResult.purchaseCompleted($0) } as @Sendable (Product.PurchaseResult) -> AppStoreMerchandisingKind.PresentationResult", { AppStoreMerchandisingKind.PresentationResult.purchaseCompleted($0) } as @Sendable (Product.PurchaseResult) -> AppStoreMerchandisingKind.PresentationResult)
        добавить("StoreKit.AppStoreMerchandisingKind.subscriptionBundle(String)", "AppStoreMerchandisingKind", "{ AppStoreMerchandisingKind.subscriptionBundle($0) } as @Sendable (String) -> AppStoreMerchandisingKind", { AppStoreMerchandisingKind.subscriptionBundle($0) } as @Sendable (String) -> AppStoreMerchandisingKind)
        добавитьОжидание("StoreKit.Product.purchase(Product,Set<Product.PurchaseOption>) async throws", "Product.PurchaseResult", "{ try await $0.purchase(options: $1) } as @Sendable (Product, Set<Product.PurchaseOption>) async throws -> Product.PurchaseResult", { try await $0.purchase(options: $1) } as @Sendable (Product, Set<Product.PurchaseOption>) async throws -> Product.PurchaseResult)
        добавить("StoreKit.SKStoreProductParameterAdvertisingPartnerToken() get", "String", "{ StoreKit.SKStoreProductParameterAdvertisingPartnerToken } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAdvertisingPartnerToken } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterAffiliateToken() get", "String", "{ StoreKit.SKStoreProductParameterAffiliateToken } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAffiliateToken } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterCampaignToken() get", "String", "{ StoreKit.SKStoreProductParameterCampaignToken } as @Sendable () -> String", { StoreKit.SKStoreProductParameterCampaignToken } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterCustomProductPageIdentifier() get", "String", "{ StoreKit.SKStoreProductParameterCustomProductPageIdentifier } as @Sendable () -> String", { StoreKit.SKStoreProductParameterCustomProductPageIdentifier } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterITunesItemIdentifier() get", "String", "{ StoreKit.SKStoreProductParameterITunesItemIdentifier } as @Sendable () -> String", { StoreKit.SKStoreProductParameterITunesItemIdentifier } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterProductIdentifier() get", "String", "{ StoreKit.SKStoreProductParameterProductIdentifier } as @Sendable () -> String", { StoreKit.SKStoreProductParameterProductIdentifier } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterProviderToken() get", "String", "{ StoreKit.SKStoreProductParameterProviderToken } as @Sendable () -> String", { StoreKit.SKStoreProductParameterProviderToken } as @Sendable () -> String)
    }
}
#endif
