// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import VideoToolbox

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2b90447040a17e87a7cae694_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VideoToolbox.VTDecompressionSessionCanAcceptFormatDescription(VTDecompressionSession,CoreMedia.CMFormatDescription)", "Bool", "VideoToolbox.VTDecompressionSessionCanAcceptFormatDescription as @MainActor @Sendable (VTDecompressionSession, CoreMedia.CMFormatDescription) -> Bool", VideoToolbox.VTDecompressionSessionCanAcceptFormatDescription as @MainActor @Sendable (VTDecompressionSession, CoreMedia.CMFormatDescription) -> Bool, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
