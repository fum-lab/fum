// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import DiscRecordingUI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdd4f9820b6a4b1d57a3a3d3c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DiscRecordingUI.DRBurnSessionGetTypeID()", "CoreFoundation.CFTypeID", "DiscRecordingUI.DRBurnSessionGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", DiscRecordingUI.DRBurnSessionGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("DiscRecordingUI.DREraseSessionGetTypeID()", "CoreFoundation.CFTypeID", "DiscRecordingUI.DREraseSessionGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", DiscRecordingUI.DREraseSessionGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
    }
}
#endif
