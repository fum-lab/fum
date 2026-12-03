// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Darwin
import Foundation
import VideoToolbox

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б83c3f783a6ae04a223bf119f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VideoToolbox.VTFrameSiloAddSampleBuffer(VTFrameSilo,CoreMedia.CMSampleBuffer)", "Darwin.OSStatus", "VideoToolbox.VTFrameSiloAddSampleBuffer as @MainActor @Sendable (VTFrameSilo, CoreMedia.CMSampleBuffer) -> Darwin.OSStatus", VideoToolbox.VTFrameSiloAddSampleBuffer as @MainActor @Sendable (VTFrameSilo, CoreMedia.CMSampleBuffer) -> Darwin.OSStatus, зависимости: ["CoreMedia", "Darwin"], главныйАктор: true)
    }
}
#endif
