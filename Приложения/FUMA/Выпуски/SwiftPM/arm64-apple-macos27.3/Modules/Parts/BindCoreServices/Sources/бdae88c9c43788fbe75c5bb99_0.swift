// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreServices
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdae88c9c43788fbe75c5bb99_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreServices.kUTExportedTypeDeclarationsKey() get", "CoreFoundation.CFString", "{ CoreServices.kUTExportedTypeDeclarationsKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreServices.kUTExportedTypeDeclarationsKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreServices.kUTImportedTypeDeclarationsKey() get", "CoreFoundation.CFString", "{ CoreServices.kUTImportedTypeDeclarationsKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreServices.kUTImportedTypeDeclarationsKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreServices.kUTTypeConformsToKey() get", "CoreFoundation.CFString", "{ CoreServices.kUTTypeConformsToKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreServices.kUTTypeConformsToKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreServices.kUTTypeDescriptionKey() get", "CoreFoundation.CFString", "{ CoreServices.kUTTypeDescriptionKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreServices.kUTTypeDescriptionKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreServices.kUTTypeIconFileKey() get", "CoreFoundation.CFString", "{ CoreServices.kUTTypeIconFileKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreServices.kUTTypeIconFileKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreServices.kUTTypeIdentifierKey() get", "CoreFoundation.CFString", "{ CoreServices.kUTTypeIdentifierKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreServices.kUTTypeIdentifierKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreServices.kUTTypeReferenceURLKey() get", "CoreFoundation.CFString", "{ CoreServices.kUTTypeReferenceURLKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreServices.kUTTypeReferenceURLKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreServices.kUTTypeTagSpecificationKey() get", "CoreFoundation.CFString", "{ CoreServices.kUTTypeTagSpecificationKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreServices.kUTTypeTagSpecificationKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreServices.kUTTypeVersionKey() get", "CoreFoundation.CFString", "{ CoreServices.kUTTypeVersionKey } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreServices.kUTTypeVersionKey } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
