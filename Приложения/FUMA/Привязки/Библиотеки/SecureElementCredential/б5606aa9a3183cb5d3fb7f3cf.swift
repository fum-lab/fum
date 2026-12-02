// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SecureElementCredential
import SwiftUI

extension КаталогAPI {
    mutating func б5606aa9a3183cb5d3fb7f3cf() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SecureElementCredential.CredentialTransaction.Configuration.!=(CredentialTransaction.Configuration,CredentialTransaction.Configuration)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (CredentialTransaction.Configuration, CredentialTransaction.Configuration) -> Bool", { $0 != $1 } as @MainActor @Sendable (CredentialTransaction.Configuration, CredentialTransaction.Configuration) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("SecureElementCredential.CredentialTransaction.Configuration.==(CredentialTransaction.Configuration,CredentialTransaction.Configuration)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (CredentialTransaction.Configuration, CredentialTransaction.Configuration) -> Bool", { $0 == $1 } as @MainActor @Sendable (CredentialTransaction.Configuration, CredentialTransaction.Configuration) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
