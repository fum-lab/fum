// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import GameSave

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe15eef932254306ece90684b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameSave.GSSyncState.rawAttachmentValueRepresentation(GSSyncState)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GSSyncState) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GSSyncState) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
