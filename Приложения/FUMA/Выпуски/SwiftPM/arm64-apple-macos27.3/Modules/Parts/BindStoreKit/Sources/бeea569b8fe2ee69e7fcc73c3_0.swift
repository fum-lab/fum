// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import StoreKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бeea569b8fe2ee69e7fcc73c3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("StoreKit.Product.SubscriptionRelationship.rawAttachmentValueRepresentation(Product.SubscriptionRelationship)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (Product.SubscriptionRelationship) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (Product.SubscriptionRelationship) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "SwiftUI"], главныйАктор: true)
    }
}
#endif
