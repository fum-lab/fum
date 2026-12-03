// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ColorSync
import CoreFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4140591b533f1d39ca1c81e9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ColorSync.CGDisplayGetDisplayIDFromUUID(CoreFoundation.CFUUID)", "UInt32", "ColorSync.CGDisplayGetDisplayIDFromUUID as @MainActor @Sendable (CoreFoundation.CFUUID) -> UInt32", ColorSync.CGDisplayGetDisplayIDFromUUID as @MainActor @Sendable (CoreFoundation.CFUUID) -> UInt32, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncCMMGetTypeID()", "CoreFoundation.CFTypeID", "ColorSync.ColorSyncCMMGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", ColorSync.ColorSyncCMMGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("ColorSync.ColorSyncDeviceSetCustomProfiles(CoreFoundation.CFString,CoreFoundation.CFUUID,CoreFoundation.CFDictionary)", "Bool", "ColorSync.ColorSyncDeviceSetCustomProfiles as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID, CoreFoundation.CFDictionary) -> Bool", ColorSync.ColorSyncDeviceSetCustomProfiles as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID, CoreFoundation.CFDictionary) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncRegisterDevice(CoreFoundation.CFString,CoreFoundation.CFUUID,CoreFoundation.CFDictionary)", "Bool", "ColorSync.ColorSyncRegisterDevice as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID, CoreFoundation.CFDictionary) -> Bool", ColorSync.ColorSyncRegisterDevice as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID, CoreFoundation.CFDictionary) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncUnregisterDevice(CoreFoundation.CFString,CoreFoundation.CFUUID)", "Bool", "ColorSync.ColorSyncUnregisterDevice as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID) -> Bool", ColorSync.ColorSyncUnregisterDevice as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
