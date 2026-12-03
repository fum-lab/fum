// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Contacts
import Foundation

@MainActor func примерContacts(_ числа: inout [String: String]) {
    числа["Contacts.CNAuthorizationStatus.init(rawValue:Int)"] = String(CNAuthorizationStatus.authorized.rawValue as Int)
    числа["Contacts.CNContactDisplayNameOrder.init(rawValue:Int)"] = String(CNContactDisplayNameOrder.familyNameFirst.rawValue as Int)
    числа["Contacts.CNContactFormatterStyle.init(rawValue:Int)"] = String(CNContactFormatterStyle.fullName.rawValue as Int)
    числа["Contacts.CNContactSortOrder.init(rawValue:Int)"] = String(CNContactSortOrder.familyName.rawValue as Int)
    числа["Contacts.CNContactType.init(rawValue:Int)"] = String(CNContactType.organization.rawValue as Int)
    числа["Contacts.CNContainerType.init(rawValue:Int)"] = String(CNContainerType.cardDAV.rawValue as Int)
    числа["Contacts.CNEntityType.init(rawValue:Int)"] = String(CNEntityType.contacts.rawValue as Int)
    числа["Contacts.CNError.Code.init(rawValue:Int)"] = String(CNError.Code.authorizationDenied.rawValue as Int)
    числа["Contacts.CNPostalAddressFormatterStyle.init(rawValue:Int)"] = String(CNPostalAddressFormatterStyle.mailingAddress.rawValue as Int)
}
