// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import PassKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2a96631cc53968bc2342754b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PassKit.PKAddressField.rawAttachmentValueRepresentation(PKAddressField)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PKAddressField) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PKAddressField) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
