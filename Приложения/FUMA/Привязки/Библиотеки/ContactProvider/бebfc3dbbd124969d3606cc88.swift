// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ContactProvider
import Contacts
import Foundation

extension КаталогAPI {
    mutating func бebfc3dbbd124969d3606cc88() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ContactProvider.ContactItem.contact(Contacts.CNMutableContact,ContactItem.Identifier)", "ContactItem", "{ ContactItem.contact($0, $1) } as @MainActor @Sendable (Contacts.CNMutableContact, ContactItem.Identifier) -> ContactItem", { ContactItem.contact($0, $1) } as @MainActor @Sendable (Contacts.CNMutableContact, ContactItem.Identifier) -> ContactItem, зависимости: ["Contacts"], главныйАктор: true)
    }
}
