// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreServices
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б90644cd7f6e97fa8feaea995_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreServices.CSBackupSetItemExcluded(CoreFoundation.CFURL,Bool,Bool)", "Darwin.OSStatus", "CoreServices.CSBackupSetItemExcluded as @MainActor @Sendable (CoreFoundation.CFURL, Bool, Bool) -> Darwin.OSStatus", CoreServices.CSBackupSetItemExcluded as @MainActor @Sendable (CoreFoundation.CFURL, Bool, Bool) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreServices.LSRegisterURL(CoreFoundation.CFURL,Bool)", "Darwin.OSStatus", "CoreServices.LSRegisterURL as @MainActor @Sendable (CoreFoundation.CFURL, Bool) -> Darwin.OSStatus", CoreServices.LSRegisterURL as @MainActor @Sendable (CoreFoundation.CFURL, Bool) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
#endif
