// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import QuickLookUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5b1d21a22fbbc42b933c8335_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLookUI.QLPreviewViewStyle.rawAttachmentValueRepresentation(QLPreviewViewStyle)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (QLPreviewViewStyle) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (QLPreviewViewStyle) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
