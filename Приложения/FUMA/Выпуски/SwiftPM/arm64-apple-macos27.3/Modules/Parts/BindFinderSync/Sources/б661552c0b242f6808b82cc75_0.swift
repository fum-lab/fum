// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import FinderSync
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б661552c0b242f6808b82cc75_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FinderSync.FIMenuKind.rawAttachmentValueRepresentation(FIMenuKind)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FIMenuKind) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (FIMenuKind) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
