// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import Social

extension КаталогAPI {
    mutating func модуль647() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Social.SLComposeViewControllerResult.rawAttachmentValueRepresentation(SLComposeViewControllerResult)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SLComposeViewControllerResult) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SLComposeViewControllerResult) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Social.SLRequestMethod.rawAttachmentValueRepresentation(SLRequestMethod)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SLRequestMethod) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SLRequestMethod) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
