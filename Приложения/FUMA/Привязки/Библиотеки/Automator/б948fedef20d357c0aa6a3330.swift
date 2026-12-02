// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Automator
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func б948fedef20d357c0aa6a3330() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Automator.AMError.Code.rawAttachmentValueRepresentation(AMError.Code)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AMError.Code) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AMError.Code) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Automator.AMLogLevel.rawAttachmentValueRepresentation(AMLogLevel)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AMLogLevel) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AMLogLevel) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
