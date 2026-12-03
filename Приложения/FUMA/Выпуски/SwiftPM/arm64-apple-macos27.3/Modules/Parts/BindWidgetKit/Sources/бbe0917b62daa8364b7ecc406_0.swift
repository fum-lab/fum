// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import WidgetKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbe0917b62daa8364b7ecc406_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.WidgetFamily.rawAttachmentValueRepresentation(WidgetFamily)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (WidgetFamily) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (WidgetFamily) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
