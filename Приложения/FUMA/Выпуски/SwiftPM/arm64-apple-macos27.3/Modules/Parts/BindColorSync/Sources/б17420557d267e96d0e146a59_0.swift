// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ColorSync
import CoreFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б17420557d267e96d0e146a59_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ColorSync.ColorSyncProfileContainsTag(ColorSyncProfile,CoreFoundation.CFString)", "Bool", "ColorSync.ColorSyncProfileContainsTag as @MainActor @Sendable (ColorSyncProfile, CoreFoundation.CFString) -> Bool", ColorSync.ColorSyncProfileContainsTag as @MainActor @Sendable (ColorSyncProfile, CoreFoundation.CFString) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncProfileGetTypeID()", "CoreFoundation.CFTypeID", "ColorSync.ColorSyncProfileGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", ColorSync.ColorSyncProfileGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
        добавить("ColorSync.ColorSyncProfileRemoveTag(ColorSyncMutableProfile,CoreFoundation.CFString)", "Void", "ColorSync.ColorSyncProfileRemoveTag as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFString) -> Void", ColorSync.ColorSyncProfileRemoveTag as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFString) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncProfileSetHeader(ColorSyncMutableProfile,CoreFoundation.CFData)", "Void", "ColorSync.ColorSyncProfileSetHeader as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFData) -> Void", ColorSync.ColorSyncProfileSetHeader as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFData) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncProfileSetTag(ColorSyncMutableProfile,CoreFoundation.CFString,CoreFoundation.CFData)", "Void", "ColorSync.ColorSyncProfileSetTag as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFString, CoreFoundation.CFData) -> Void", ColorSync.ColorSyncProfileSetTag as @MainActor @Sendable (ColorSyncMutableProfile, CoreFoundation.CFString, CoreFoundation.CFData) -> Void, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ColorSync.ColorSyncTransformGetTypeID()", "CoreFoundation.CFTypeID", "ColorSync.ColorSyncTransformGetTypeID as @Sendable () -> CoreFoundation.CFTypeID", ColorSync.ColorSyncTransformGetTypeID as @Sendable () -> CoreFoundation.CFTypeID, зависимости: ["CoreFoundation"])
    }
}
#endif
