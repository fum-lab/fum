// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKit
import CoreVideo
import Foundation

extension КаталогAPI {
    mutating func б6b4eb417e0a0c6c9a292afd2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKit.Accessory.LocationName.rawAttachmentValueRepresentation(Accessory.LocationName)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (Accessory.LocationName) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (Accessory.LocationName) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("ARKit.CameraFrame.Sample.buffer(CameraFrame.Sample)", "CoreVideo.CVReadOnlyPixelBuffer", "{ $0.buffer } as @Sendable (CameraFrame.Sample) -> CoreVideo.CVReadOnlyPixelBuffer", { $0.buffer } as @Sendable (CameraFrame.Sample) -> CoreVideo.CVReadOnlyPixelBuffer, зависимости: ["CoreVideo"])
        добавить("ARKit.CameraRegionAnchor.pixelBuffer(CameraRegionAnchor)", "CoreVideo.CVReadOnlyPixelBuffer?", "{ $0.pixelBuffer } as @Sendable (CameraRegionAnchor) -> CoreVideo.CVReadOnlyPixelBuffer?", { $0.pixelBuffer } as @Sendable (CameraRegionAnchor) -> CoreVideo.CVReadOnlyPixelBuffer?, зависимости: ["CoreVideo"])
        добавить("ARKit.SurfaceClassification.rawAttachmentValueRepresentation(SurfaceClassification)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SurfaceClassification) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SurfaceClassification) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
