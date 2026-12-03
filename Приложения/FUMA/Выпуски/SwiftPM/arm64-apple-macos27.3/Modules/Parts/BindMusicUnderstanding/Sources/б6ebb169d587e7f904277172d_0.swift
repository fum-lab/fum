// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import MusicUnderstanding

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6ebb169d587e7f904277172d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MusicUnderstanding.KeyResult.Mode.rawAttachmentValueRepresentation(KeyResult.Mode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (KeyResult.Mode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (KeyResult.Mode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MusicUnderstanding.KeyResult.Tonic.rawAttachmentValueRepresentation(KeyResult.Tonic)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (KeyResult.Tonic) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (KeyResult.Tonic) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
