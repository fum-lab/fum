// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import MetalKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б62f281e19c793ada3776ab58_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalKit.MTKModelError.rawAttachmentValueRepresentation(MTKModelError)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKModelError) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKModelError) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MetalKit.MTKTextureLoader.CubeLayout.rawAttachmentValueRepresentation(MTKTextureLoader.CubeLayout)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKTextureLoader.CubeLayout) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKTextureLoader.CubeLayout) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MetalKit.MTKTextureLoader.Error.rawAttachmentValueRepresentation(MTKTextureLoader.Error)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKTextureLoader.Error) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKTextureLoader.Error) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MetalKit.MTKTextureLoader.Option.rawAttachmentValueRepresentation(MTKTextureLoader.Option)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKTextureLoader.Option) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKTextureLoader.Option) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("MetalKit.MTKTextureLoader.Origin.rawAttachmentValueRepresentation(MTKTextureLoader.Origin)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKTextureLoader.Origin) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MTKTextureLoader.Origin) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
