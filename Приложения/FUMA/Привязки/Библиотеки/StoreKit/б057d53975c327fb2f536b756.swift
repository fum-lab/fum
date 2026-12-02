// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import StoreKit

extension КаталогAPI {
    mutating func б057d53975c327fb2f536b756() {
        часть0()
    }

    private mutating func часть0() {
        добавить("StoreKit.Product.PromotionInfo.Visibility.rawAttachmentValueRepresentation(Product.PromotionInfo.Visibility)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (Product.PromotionInfo.Visibility) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (Product.PromotionInfo.Visibility) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("StoreKit.SKAdNetwork.CoarseConversionValue.rawAttachmentValueRepresentation(SKAdNetwork.CoarseConversionValue)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SKAdNetwork.CoarseConversionValue) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SKAdNetwork.CoarseConversionValue) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
