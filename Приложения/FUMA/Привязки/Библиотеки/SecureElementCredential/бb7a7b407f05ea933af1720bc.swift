// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SecureElementCredential
import UIKit

extension КаталогAPI {
    mutating func бb7a7b407f05ea933af1720bc() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SecureElementCredential.CredentialSessionWindowSceneEvent.!=(CredentialSessionWindowSceneEvent,CredentialSessionWindowSceneEvent)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (CredentialSessionWindowSceneEvent, CredentialSessionWindowSceneEvent) -> Bool", { $0 != $1 } as @MainActor @Sendable (CredentialSessionWindowSceneEvent, CredentialSessionWindowSceneEvent) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
        добавить("SecureElementCredential.CredentialSessionWindowSceneEvent.==(CredentialSessionWindowSceneEvent,CredentialSessionWindowSceneEvent)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (CredentialSessionWindowSceneEvent, CredentialSessionWindowSceneEvent) -> Bool", { $0 == $1 } as @MainActor @Sendable (CredentialSessionWindowSceneEvent, CredentialSessionWindowSceneEvent) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
        добавить("SecureElementCredential.CredentialSessionWindowSceneEvent.description(CredentialSessionWindowSceneEvent)", "String", "{ $0.description } as @MainActor @Sendable (CredentialSessionWindowSceneEvent) -> String", { $0.description } as @MainActor @Sendable (CredentialSessionWindowSceneEvent) -> String, зависимости: ["UIKit"], главныйАктор: true)
        добавить("SecureElementCredential.CredentialSessionWindowSceneEvent.hashValue(CredentialSessionWindowSceneEvent)", "Int", "{ $0.hashValue } as @MainActor @Sendable (CredentialSessionWindowSceneEvent) -> Int", { $0.hashValue } as @MainActor @Sendable (CredentialSessionWindowSceneEvent) -> Int, зависимости: ["UIKit"], главныйАктор: true)
        добавить("SecureElementCredential.CredentialSessionWindowSceneEvent.presentation()", "CredentialSessionWindowSceneEvent", "{ CredentialSessionWindowSceneEvent.presentation } as @MainActor @Sendable () -> CredentialSessionWindowSceneEvent", { CredentialSessionWindowSceneEvent.presentation } as @MainActor @Sendable () -> CredentialSessionWindowSceneEvent, зависимости: ["UIKit"], главныйАктор: true)
        добавить("SecureElementCredential.CredentialSessionWindowSceneEvent.readerDetected()", "CredentialSessionWindowSceneEvent", "{ CredentialSessionWindowSceneEvent.readerDetected } as @MainActor @Sendable () -> CredentialSessionWindowSceneEvent", { CredentialSessionWindowSceneEvent.readerDetected } as @MainActor @Sendable () -> CredentialSessionWindowSceneEvent, зависимости: ["UIKit"], главныйАктор: true)
    }
}
