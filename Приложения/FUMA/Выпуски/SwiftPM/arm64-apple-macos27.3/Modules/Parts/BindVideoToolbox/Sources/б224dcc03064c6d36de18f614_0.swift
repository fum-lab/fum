// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import VideoToolbox

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б224dcc03064c6d36de18f614_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.rawAttachmentValueRepresentation(VTHDRPerFrameMetadataGenerationSession.HDRFormat)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTHDRPerFrameMetadataGenerationSession.HDRFormat) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (VTHDRPerFrameMetadataGenerationSession.HDRFormat) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
