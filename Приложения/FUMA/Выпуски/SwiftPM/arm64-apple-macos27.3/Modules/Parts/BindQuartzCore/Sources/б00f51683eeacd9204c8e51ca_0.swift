// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import QuartzCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б00f51683eeacd9204c8e51ca_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuartzCore.CAAutoresizingMask.rawAttachmentValueRepresentation(CAAutoresizingMask)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CAAutoresizingMask) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CAAutoresizingMask) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("QuartzCore.CAConstraintAttribute.rawAttachmentValueRepresentation(CAConstraintAttribute)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CAConstraintAttribute) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (CAConstraintAttribute) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
