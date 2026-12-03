// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import QuickLook

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa8344404b2589f50f9d9d7f3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLook.kQLPreviewPropertyTextEncodingNameKey() get", "CoreFoundation.CFString?", "{ QuickLook.kQLPreviewPropertyTextEncodingNameKey } as @MainActor @Sendable () -> CoreFoundation.CFString?", { QuickLook.kQLPreviewPropertyTextEncodingNameKey } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuickLook.kQLThumbnailOptionIconModeKey() get", "CoreFoundation.CFString?", "{ QuickLook.kQLThumbnailOptionIconModeKey } as @MainActor @Sendable () -> CoreFoundation.CFString?", { QuickLook.kQLThumbnailOptionIconModeKey } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("QuickLook.kQLThumbnailOptionScaleFactorKey() get", "CoreFoundation.CFString?", "{ QuickLook.kQLThumbnailOptionScaleFactorKey } as @MainActor @Sendable () -> CoreFoundation.CFString?", { QuickLook.kQLThumbnailOptionScaleFactorKey } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
