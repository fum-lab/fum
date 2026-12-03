// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import ParavirtualizedGraphics

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa6a3448f9551f6c791c16b4d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ParavirtualizedGraphics.PGResumeErrorCode.rawAttachmentValueRepresentation(PGResumeErrorCode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PGResumeErrorCode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PGResumeErrorCode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
