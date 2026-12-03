// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Contacts
import ContactsUI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1a6fdbaa9df674b8bfa48ecd_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ContactsUI.CNContactViewController.contact(CNContactViewController)", "Contacts.CNContact?", "{ $0.contact } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNContact?", { $0.contact } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNContact?, зависимости: ["Contacts"], главныйАктор: true)
        добавитьИзменение("ContactsUI.CNContactViewController.contact(CNContactViewController,Contacts.CNContact?) set", "Void", "{ $0.contact = $1 } as @MainActor @Sendable (inout CNContactViewController, Contacts.CNContact?) -> Void", { $0.contact = $1 } as @MainActor @Sendable (inout CNContactViewController, Contacts.CNContact?) -> Void, зависимости: ["Contacts"], главныйАктор: true)
    }
}
#endif
