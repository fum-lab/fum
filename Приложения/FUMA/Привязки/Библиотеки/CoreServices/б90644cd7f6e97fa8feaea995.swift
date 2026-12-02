// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreServices
import Darwin
import Foundation

extension КаталогAPI {
    mutating func б90644cd7f6e97fa8feaea995() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreServices.CSBackupSetItemExcluded(CoreFoundation.CFURL,Bool,Bool)", "Darwin.OSStatus", "CoreServices.CSBackupSetItemExcluded as @MainActor @Sendable (CoreFoundation.CFURL, Bool, Bool) -> Darwin.OSStatus", CoreServices.CSBackupSetItemExcluded as @MainActor @Sendable (CoreFoundation.CFURL, Bool, Bool) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
        добавить("CoreServices.LSRegisterURL(CoreFoundation.CFURL,Bool)", "Darwin.OSStatus", "CoreServices.LSRegisterURL as @MainActor @Sendable (CoreFoundation.CFURL, Bool) -> Darwin.OSStatus", CoreServices.LSRegisterURL as @MainActor @Sendable (CoreFoundation.CFURL, Bool) -> Darwin.OSStatus, зависимости: ["CoreFoundation", "Darwin"], главныйАктор: true)
    }
}
