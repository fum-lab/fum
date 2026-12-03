// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import IOKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б20831ffe6528212fc557d95e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOKit.IORegistryEntryIDMatching(UInt64)", "CoreFoundation.CFMutableDictionary?", "IOKit.IORegistryEntryIDMatching as @MainActor @Sendable (UInt64) -> CoreFoundation.CFMutableDictionary?", IOKit.IORegistryEntryIDMatching as @MainActor @Sendable (UInt64) -> CoreFoundation.CFMutableDictionary?, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
