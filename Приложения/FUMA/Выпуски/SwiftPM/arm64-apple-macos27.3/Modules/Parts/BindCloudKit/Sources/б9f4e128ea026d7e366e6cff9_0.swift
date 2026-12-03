// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CloudKit
import Contacts
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9f4e128ea026d7e366e6cff9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CloudKit.CKShare.AccessRequester.contact(CKShare.AccessRequester)", "Contacts.CNContact", "{ $0.contact } as @MainActor @Sendable (CKShare.AccessRequester) -> Contacts.CNContact", { $0.contact } as @MainActor @Sendable (CKShare.AccessRequester) -> Contacts.CNContact, зависимости: ["Contacts"], главныйАктор: true)
        добавить("CloudKit.CKShare.BlockedIdentity.contact(CKShare.BlockedIdentity)", "Contacts.CNContact", "{ $0.contact } as @MainActor @Sendable (CKShare.BlockedIdentity) -> Contacts.CNContact", { $0.contact } as @MainActor @Sendable (CKShare.BlockedIdentity) -> Contacts.CNContact, зависимости: ["Contacts"], главныйАктор: true)
    }
}
#endif
