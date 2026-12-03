// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0b5f5afdf93d7c659d48f154_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMedia.CMTimebaseSetAnchorTime(CMTimebase,CMTime,CMTime)", "Darwin.OSStatus", "CoreMedia.CMTimebaseSetAnchorTime as @Sendable (CMTimebase, CMTime, CMTime) -> Darwin.OSStatus", CoreMedia.CMTimebaseSetAnchorTime as @Sendable (CMTimebase, CMTime, CMTime) -> Darwin.OSStatus, зависимости: ["Darwin"])
    }
}
#endif
