// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Contacts
import ContactsUI
import Foundation

extension КаталогAPI {
    mutating func бe8f33c45cba9d9fe87393270() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ContactsUI.CNContactViewController.contact(CNContactViewController)", "Contacts.CNContact", "{ $0.contact } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNContact", { $0.contact } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNContact, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ContactsUI.CNContactViewController.contactStore(CNContactViewController)", "Contacts.CNContactStore?", "{ $0.contactStore } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNContactStore?", { $0.contactStore } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNContactStore?, зависимости: ["Contacts"], главныйАктор: true)
        добавитьИзменение("ContactsUI.CNContactViewController.contactStore(CNContactViewController,Contacts.CNContactStore?) set", "Void", "{ $0.contactStore = $1 } as @MainActor @Sendable (inout CNContactViewController, Contacts.CNContactStore?) -> Void", { $0.contactStore = $1 } as @MainActor @Sendable (inout CNContactViewController, Contacts.CNContactStore?) -> Void, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ContactsUI.CNContactViewController.init(for:Contacts.CNContact)", "CNContactViewController", "{ CNContactViewController(for: $0) } as @MainActor @Sendable (Contacts.CNContact) -> CNContactViewController", { CNContactViewController(for: $0) } as @MainActor @Sendable (Contacts.CNContact) -> CNContactViewController, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ContactsUI.CNContactViewController.init(forNewContact:Contacts.CNContact?)", "CNContactViewController", "{ CNContactViewController(forNewContact: $0) } as @MainActor @Sendable (Contacts.CNContact?) -> CNContactViewController", { CNContactViewController(forNewContact: $0) } as @MainActor @Sendable (Contacts.CNContact?) -> CNContactViewController, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ContactsUI.CNContactViewController.init(forUnknownContact:Contacts.CNContact)", "CNContactViewController", "{ CNContactViewController(forUnknownContact: $0) } as @MainActor @Sendable (Contacts.CNContact) -> CNContactViewController", { CNContactViewController(forUnknownContact: $0) } as @MainActor @Sendable (Contacts.CNContact) -> CNContactViewController, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ContactsUI.CNContactViewController.parentContainer(CNContactViewController)", "Contacts.CNContainer?", "{ $0.parentContainer } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNContainer?", { $0.parentContainer } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNContainer?, зависимости: ["Contacts"], главныйАктор: true)
        добавитьИзменение("ContactsUI.CNContactViewController.parentContainer(CNContactViewController,Contacts.CNContainer?) set", "Void", "{ $0.parentContainer = $1 } as @MainActor @Sendable (inout CNContactViewController, Contacts.CNContainer?) -> Void", { $0.parentContainer = $1 } as @MainActor @Sendable (inout CNContactViewController, Contacts.CNContainer?) -> Void, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ContactsUI.CNContactViewController.parentGroup(CNContactViewController)", "Contacts.CNGroup?", "{ $0.parentGroup } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNGroup?", { $0.parentGroup } as @MainActor @Sendable (CNContactViewController) -> Contacts.CNGroup?, зависимости: ["Contacts"], главныйАктор: true)
        добавитьИзменение("ContactsUI.CNContactViewController.parentGroup(CNContactViewController,Contacts.CNGroup?) set", "Void", "{ $0.parentGroup = $1 } as @MainActor @Sendable (inout CNContactViewController, Contacts.CNGroup?) -> Void", { $0.parentGroup = $1 } as @MainActor @Sendable (inout CNContactViewController, Contacts.CNGroup?) -> Void, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ContactsUI.CNMutableContact.id(Contacts.CNMutableContact)", "Foundation.UUID", "{ $0.id } as @MainActor @Sendable (Contacts.CNMutableContact) -> Foundation.UUID", { $0.id } as @MainActor @Sendable (Contacts.CNMutableContact) -> Foundation.UUID, зависимости: ["Contacts"], главныйАктор: true)
    }
}
