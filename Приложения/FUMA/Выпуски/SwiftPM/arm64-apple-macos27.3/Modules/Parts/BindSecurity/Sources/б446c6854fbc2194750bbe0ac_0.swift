// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import Security

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б446c6854fbc2194750bbe0ac_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Security.SecCreateSharedWebCredentialPassword()", "CoreFoundation.CFString?", "Security.SecCreateSharedWebCredentialPassword as @MainActor @Sendable () -> CoreFoundation.CFString?", Security.SecCreateSharedWebCredentialPassword as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("Security.kSecSharedPassword() get", "CoreFoundation.CFString", "{ Security.kSecSharedPassword } as @MainActor @Sendable () -> CoreFoundation.CFString", { Security.kSecSharedPassword } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
