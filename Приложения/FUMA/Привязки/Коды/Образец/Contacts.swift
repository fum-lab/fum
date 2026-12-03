// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Contacts
import Foundation

@MainActor func примерContacts(_ значения: inout [String: String]) {
    значения["Contacts.CNAuthorizationStatus.init(rawValue:Int)"] = String(CNAuthorizationStatus.authorized.rawValue as Int)
    значения["Contacts.CNContactDisplayNameOrder.init(rawValue:Int)"] = String(CNContactDisplayNameOrder.familyNameFirst.rawValue as Int)
    значения["Contacts.CNContactFormatterStyle.init(rawValue:Int)"] = String(CNContactFormatterStyle.fullName.rawValue as Int)
    значения["Contacts.CNContactSortOrder.init(rawValue:Int)"] = String(CNContactSortOrder.familyName.rawValue as Int)
    значения["Contacts.CNContactType.init(rawValue:Int)"] = String(CNContactType.organization.rawValue as Int)
    значения["Contacts.CNContainerType.init(rawValue:Int)"] = String(CNContainerType.cardDAV.rawValue as Int)
    значения["Contacts.CNEntityType.init(rawValue:Int)"] = String(CNEntityType.contacts.rawValue as Int)
    значения["Contacts.CNError.Code.init(rawValue:Int)"] = String(CNError.Code.authorizationDenied.rawValue as Int)
    значения["Contacts.CNPostalAddressFormatterStyle.init(rawValue:Int)"] = String(CNPostalAddressFormatterStyle.mailingAddress.rawValue as Int)
}
