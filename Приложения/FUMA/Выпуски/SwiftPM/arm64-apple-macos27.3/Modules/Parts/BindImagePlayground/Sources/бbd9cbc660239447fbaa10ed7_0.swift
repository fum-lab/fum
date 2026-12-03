// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import ImagePlayground

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbd9cbc660239447fbaa10ed7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImagePlayground.ImagePlaygroundOptions.CreationStrategy.rawAttachmentValueRepresentation(ImagePlaygroundOptions.CreationStrategy)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImagePlaygroundOptions.CreationStrategy) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImagePlaygroundOptions.CreationStrategy) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ImagePlayground.ImagePlaygroundOptions.CreationVariety.rawAttachmentValueRepresentation(ImagePlaygroundOptions.CreationVariety)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImagePlaygroundOptions.CreationVariety) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImagePlaygroundOptions.CreationVariety) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ImagePlayground.ImagePlaygroundOptions.Personalization.rawAttachmentValueRepresentation(ImagePlaygroundOptions.Personalization)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImagePlaygroundOptions.Personalization) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImagePlaygroundOptions.Personalization) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
