// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0e341129c367e5c0a62367db_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureDimension.rawAttachmentValueRepresentation(PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureDimension)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureDimension) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureDimension) -> CoreVideo.CVAttachmentRawValue, импорт: "RealityKit", зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("RealityFoundation.PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureMapOutputs.rawAttachmentValueRepresentation(PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureMapOutputs)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureMapOutputs) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PhotogrammetrySession.Configuration.CustomDetailSpecification.TextureMapOutputs) -> CoreVideo.CVAttachmentRawValue, импорт: "RealityKit", зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
