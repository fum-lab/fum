// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreMedia
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б28e8297b3b6ae19875ef6b9e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMedia.CMAudioDeviceClockSetAudioDeviceUID(CMClock,CoreFoundation.CFString?)", "Darwin.OSStatus", "CoreMedia.CMAudioDeviceClockSetAudioDeviceUID as @MainActor @Sendable (CMClock, CoreFoundation.CFString?) -> Darwin.OSStatus", CoreMedia.CMAudioDeviceClockSetAudioDeviceUID as @MainActor @Sendable (CMClock, CoreFoundation.CFString?) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
