// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import QuickLookThumbnailing

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б349f748313bfb3c24a443c7a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLookThumbnailing.QLThumbnailRepresentation.cgImage(QLThumbnailRepresentation)", "CoreGraphics.CGImage", "{ $0.cgImage } as @MainActor @Sendable (QLThumbnailRepresentation) -> CoreGraphics.CGImage", { $0.cgImage } as @MainActor @Sendable (QLThumbnailRepresentation) -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
