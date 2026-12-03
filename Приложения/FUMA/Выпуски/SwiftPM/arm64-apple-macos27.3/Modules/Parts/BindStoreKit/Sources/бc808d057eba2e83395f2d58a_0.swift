// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import StoreKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc808d057eba2e83395f2d58a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("StoreKit.Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason.rawAttachmentValueRepresentation(Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (Product.SubscriptionInfo.MultiSeatDataSharingConsentEligibility.IneligibilityReason) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
