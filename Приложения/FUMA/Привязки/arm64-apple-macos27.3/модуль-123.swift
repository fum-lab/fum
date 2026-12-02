// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CloudKit
import Contacts
import Foundation

extension КаталогAPI {
    mutating func модуль123() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CloudKit.CKShare.AccessRequester.contact(CKShare.AccessRequester)", "Contacts.CNContact", "{ $0.contact } as @MainActor @Sendable (CKShare.AccessRequester) -> Contacts.CNContact", { $0.contact } as @MainActor @Sendable (CKShare.AccessRequester) -> Contacts.CNContact, зависимости: ["Contacts"], главныйАктор: true)
        добавить("CloudKit.CKShare.BlockedIdentity.contact(CKShare.BlockedIdentity)", "Contacts.CNContact", "{ $0.contact } as @MainActor @Sendable (CKShare.BlockedIdentity) -> Contacts.CNContact", { $0.contact } as @MainActor @Sendable (CKShare.BlockedIdentity) -> Contacts.CNContact, зависимости: ["Contacts"], главныйАктор: true)
    }
}
