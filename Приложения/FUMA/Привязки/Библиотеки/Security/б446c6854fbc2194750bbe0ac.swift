// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import Security

extension КаталогAPI {
    mutating func б446c6854fbc2194750bbe0ac() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Security.SecCreateSharedWebCredentialPassword()", "CoreFoundation.CFString?", "Security.SecCreateSharedWebCredentialPassword as @MainActor @Sendable () -> CoreFoundation.CFString?", Security.SecCreateSharedWebCredentialPassword as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("Security.kSecSharedPassword() get", "CoreFoundation.CFString", "{ Security.kSecSharedPassword } as @MainActor @Sendable () -> CoreFoundation.CFString", { Security.kSecSharedPassword } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
