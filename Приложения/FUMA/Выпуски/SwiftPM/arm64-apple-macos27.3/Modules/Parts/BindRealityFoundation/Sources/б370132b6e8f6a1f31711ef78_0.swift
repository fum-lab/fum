// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б370132b6e8f6a1f31711ef78_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityFoundation.GaussianSplatEvents.RenderingChanged.Status.rawAttachmentValueRepresentation(GaussianSplatEvents.RenderingChanged.Status)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GaussianSplatEvents.RenderingChanged.Status) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GaussianSplatEvents.RenderingChanged.Status) -> CoreVideo.CVAttachmentRawValue, импорт: "RealityKit", зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("RealityFoundation.GaussianSplatResource.SphericalHarmonicDegree.rawAttachmentValueRepresentation(GaussianSplatResource.SphericalHarmonicDegree)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GaussianSplatResource.SphericalHarmonicDegree) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (GaussianSplatResource.SphericalHarmonicDegree) -> CoreVideo.CVAttachmentRawValue, импорт: "RealityKit", зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
