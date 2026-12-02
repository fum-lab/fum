// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ColorSync
import CoreFoundation
import Foundation

extension КаталогAPI {
    mutating func модуль128() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ColorSync.CGDisplayGetDisplayIDFromUUID(CoreFoundation.CFUUID)", "UInt32", "ColorSync.CGDisplayGetDisplayIDFromUUID as @MainActor @Sendable (CoreFoundation.CFUUID) -> UInt32", ColorSync.CGDisplayGetDisplayIDFromUUID as @MainActor @Sendable (CoreFoundation.CFUUID) -> UInt32, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncCMMGetTypeID()", "CoreFoundation.CFTypeID", "ColorSync.ColorSyncCMMGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", ColorSync.ColorSyncCMMGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("ColorSync.ColorSyncDeviceSetCustomProfiles(CoreFoundation.CFString,CoreFoundation.CFUUID,CoreFoundation.CFDictionary)", "Bool", "ColorSync.ColorSyncDeviceSetCustomProfiles as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID, CoreFoundation.CFDictionary) -> Bool", ColorSync.ColorSyncDeviceSetCustomProfiles as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID, CoreFoundation.CFDictionary) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncProfileContainsTag(ColorSyncProfile,CoreFoundation.CFString)", "Bool", "ColorSync.ColorSyncProfileContainsTag as @MainActor @Sendable (ColorSyncProfile, CoreFoundation.CFString) -> Bool", ColorSync.ColorSyncProfileContainsTag as @MainActor @Sendable (ColorSyncProfile, CoreFoundation.CFString) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncProfileGetTypeID()", "CoreFoundation.CFTypeID", "ColorSync.ColorSyncProfileGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", ColorSync.ColorSyncProfileGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("ColorSync.ColorSyncProfileRemoveTag(ColorSyncMutableProfile,CoreFoundation.CFString)", "Void", "ColorSync.ColorSyncProfileRemoveTag as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFString) -> Void", ColorSync.ColorSyncProfileRemoveTag as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFString) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncProfileSetHeader(ColorSyncMutableProfile,CoreFoundation.CFData)", "Void", "ColorSync.ColorSyncProfileSetHeader as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFData) -> Void", ColorSync.ColorSyncProfileSetHeader as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFData) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncProfileSetTag(ColorSyncMutableProfile,CoreFoundation.CFString,CoreFoundation.CFData)", "Void", "ColorSync.ColorSyncProfileSetTag as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFString, CoreFoundation.CFData) -> Void", ColorSync.ColorSyncProfileSetTag as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFString, CoreFoundation.CFData) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncRegisterDevice(CoreFoundation.CFString,CoreFoundation.CFUUID,CoreFoundation.CFDictionary)", "Bool", "ColorSync.ColorSyncRegisterDevice as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID, CoreFoundation.CFDictionary) -> Bool", ColorSync.ColorSyncRegisterDevice as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID, CoreFoundation.CFDictionary) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncTransformGetTypeID()", "CoreFoundation.CFTypeID", "ColorSync.ColorSyncTransformGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", ColorSync.ColorSyncTransformGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("ColorSync.ColorSyncUnregisterDevice(CoreFoundation.CFString,CoreFoundation.CFUUID)", "Bool", "ColorSync.ColorSyncUnregisterDevice as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID) -> Bool", ColorSync.ColorSyncUnregisterDevice as @MainActor @Sendable (CoreFoundation.CFString, CoreFoundation.CFUUID) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
