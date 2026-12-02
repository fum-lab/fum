// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import StoreKit

extension КаталогAPI {
    mutating func б7c0ed0769b002fe60e84a07d() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("StoreKit.ExternalLinkAccount.canOpen() async", "Bool", "{ await ExternalLinkAccount.canOpen } as @Sendable () async -> Bool", { await ExternalLinkAccount.canOpen } as @Sendable () async -> Bool)
        добавитьОжидание("StoreKit.ExternalLinkAccount.open() async throws", "Void", "{ try await ExternalLinkAccount.open() } as @Sendable () async throws -> Void", { try await ExternalLinkAccount.open() } as @Sendable () async throws -> Void)
        добавить("StoreKit.SKStoreProductParameterAdNetworkAttributionSignature() get", "String", "{ StoreKit.SKStoreProductParameterAdNetworkAttributionSignature } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAdNetworkAttributionSignature } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterAdNetworkCampaignIdentifier() get", "String", "{ StoreKit.SKStoreProductParameterAdNetworkCampaignIdentifier } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAdNetworkCampaignIdentifier } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterAdNetworkIdentifier() get", "String", "{ StoreKit.SKStoreProductParameterAdNetworkIdentifier } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAdNetworkIdentifier } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterAdNetworkNonce() get", "String", "{ StoreKit.SKStoreProductParameterAdNetworkNonce } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAdNetworkNonce } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterAdNetworkSourceAppStoreIdentifier() get", "String", "{ StoreKit.SKStoreProductParameterAdNetworkSourceAppStoreIdentifier } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAdNetworkSourceAppStoreIdentifier } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterAdNetworkSourceIdentifier() get", "String", "{ StoreKit.SKStoreProductParameterAdNetworkSourceIdentifier } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAdNetworkSourceIdentifier } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterAdNetworkTimestamp() get", "String", "{ StoreKit.SKStoreProductParameterAdNetworkTimestamp } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAdNetworkTimestamp } as @Sendable () -> String)
        добавить("StoreKit.SKStoreProductParameterAdNetworkVersion() get", "String", "{ StoreKit.SKStoreProductParameterAdNetworkVersion } as @Sendable () -> String", { StoreKit.SKStoreProductParameterAdNetworkVersion } as @Sendable () -> String)
    }
}
