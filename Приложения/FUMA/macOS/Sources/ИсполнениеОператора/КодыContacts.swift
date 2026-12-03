// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Contacts
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыContacts() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Contacts.CNAuthorizationStatus.rawValue(CNAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (CNAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (CNAuthorizationStatus) -> Int)
        добавить("Contacts.CNContactDisplayNameOrder.rawValue(CNContactDisplayNameOrder)", "Int", "{ $0.rawValue } as @Sendable (CNContactDisplayNameOrder) -> Int", { $0.rawValue } as @Sendable (CNContactDisplayNameOrder) -> Int)
        добавить("Contacts.CNContactFormatterStyle.rawValue(CNContactFormatterStyle)", "Int", "{ $0.rawValue } as @Sendable (CNContactFormatterStyle) -> Int", { $0.rawValue } as @Sendable (CNContactFormatterStyle) -> Int)
        добавить("Contacts.CNContactSortOrder.rawValue(CNContactSortOrder)", "Int", "{ $0.rawValue } as @Sendable (CNContactSortOrder) -> Int", { $0.rawValue } as @Sendable (CNContactSortOrder) -> Int)
        добавить("Contacts.CNContactType.rawValue(CNContactType)", "Int", "{ $0.rawValue } as @Sendable (CNContactType) -> Int", { $0.rawValue } as @Sendable (CNContactType) -> Int)
        добавить("Contacts.CNContainerType.rawValue(CNContainerType)", "Int", "{ $0.rawValue } as @Sendable (CNContainerType) -> Int", { $0.rawValue } as @Sendable (CNContainerType) -> Int)
        добавить("Contacts.CNEntityType.rawValue(CNEntityType)", "Int", "{ $0.rawValue } as @Sendable (CNEntityType) -> Int", { $0.rawValue } as @Sendable (CNEntityType) -> Int)
        добавить("Contacts.CNError.Code.rawValue(CNError.Code)", "Int", "{ $0.rawValue } as @Sendable (CNError.Code) -> Int", { $0.rawValue } as @Sendable (CNError.Code) -> Int)
        добавить("Contacts.CNPostalAddressFormatterStyle.rawValue(CNPostalAddressFormatterStyle)", "Int", "{ $0.rawValue } as @Sendable (CNPostalAddressFormatterStyle) -> Int", { $0.rawValue } as @Sendable (CNPostalAddressFormatterStyle) -> Int)
    }
}
#endif
