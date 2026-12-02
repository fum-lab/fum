// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ContactsUI
import Foundation

extension КаталогAPI {
    mutating func б07a718748d654184732b82ff() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ContactsUI.ContactAccessButton.Caption.!=(ContactAccessButton.Caption,ContactAccessButton.Caption)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (ContactAccessButton.Caption, ContactAccessButton.Caption) -> Bool", { $0 != $1 } as @MainActor @Sendable (ContactAccessButton.Caption, ContactAccessButton.Caption) -> Bool, главныйАктор: true)
        добавить("ContactsUI.ContactAccessButton.Caption.defaultText()", "ContactAccessButton.Caption", "{ ContactAccessButton.Caption.defaultText } as @MainActor @Sendable () -> ContactAccessButton.Caption", { ContactAccessButton.Caption.defaultText } as @MainActor @Sendable () -> ContactAccessButton.Caption, главныйАктор: true)
        добавить("ContactsUI.ContactAccessButton.Caption.email()", "ContactAccessButton.Caption", "{ ContactAccessButton.Caption.email } as @MainActor @Sendable () -> ContactAccessButton.Caption", { ContactAccessButton.Caption.email } as @MainActor @Sendable () -> ContactAccessButton.Caption, главныйАктор: true)
        добавить("ContactsUI.ContactAccessButton.Caption.hashValue(ContactAccessButton.Caption)", "Int", "{ $0.hashValue } as @MainActor @Sendable (ContactAccessButton.Caption) -> Int", { $0.hashValue } as @MainActor @Sendable (ContactAccessButton.Caption) -> Int, главныйАктор: true)
        добавить("ContactsUI.ContactAccessButton.Caption.init(rawValue:String)", "ContactAccessButton.Caption?", "{ ContactAccessButton.Caption(rawValue: $0) } as @MainActor @Sendable (String) -> ContactAccessButton.Caption?", { ContactAccessButton.Caption(rawValue: $0) } as @MainActor @Sendable (String) -> ContactAccessButton.Caption?, главныйАктор: true)
        добавить("ContactsUI.ContactAccessButton.Caption.phone()", "ContactAccessButton.Caption", "{ ContactAccessButton.Caption.phone } as @MainActor @Sendable () -> ContactAccessButton.Caption", { ContactAccessButton.Caption.phone } as @MainActor @Sendable () -> ContactAccessButton.Caption, главныйАктор: true)
        добавить("ContactsUI.ContactAccessButton.Caption.rawValue(ContactAccessButton.Caption)", "String", "{ $0.rawValue } as @MainActor @Sendable (ContactAccessButton.Caption) -> String", { $0.rawValue } as @MainActor @Sendable (ContactAccessButton.Caption) -> String, главныйАктор: true)
        добавить("ContactsUI.ContactAccessButton.Style.automatic()", "ContactAccessButton.Style", "{ ContactAccessButton.Style.automatic } as @MainActor @Sendable () -> ContactAccessButton.Style", { ContactAccessButton.Style.automatic } as @MainActor @Sendable () -> ContactAccessButton.Style, главныйАктор: true)
    }
}
