// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import MediaToolbox

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б2e53fb79c531eb2da7be31e3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaToolbox.MTAudioProcessingTapGetTypeID()", "CoreFoundation.CFTypeID", "MediaToolbox.MTAudioProcessingTapGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", MediaToolbox.MTAudioProcessingTapGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
    }
}
#endif
