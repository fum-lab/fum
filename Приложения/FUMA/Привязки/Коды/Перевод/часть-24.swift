// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Contacts
import Foundation
@MainActor func часть3495(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNAuthorizationStatus.authorized()", { CNAuthorizationStatus.authorized } as @Sendable () -> CNAuthorizationStatus)
    } else {
        try обработать("Contacts.CNAuthorizationStatus.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNAuthorizationStatus.rawValue(CNAuthorizationStatus)", { $0.rawValue } as @Sendable (CNAuthorizationStatus) -> Int)
    } else {
        try обработать("Contacts.CNAuthorizationStatus.rawValue(CNAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3498(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNAuthorizationStatus.init(rawValue:Int)", { CNAuthorizationStatus(rawValue: $0) } as @Sendable (Int) -> CNAuthorizationStatus?)
    } else {
        try обработать("Contacts.CNAuthorizationStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNAuthorizationStatus.rawValue(CNAuthorizationStatus)", { $0.rawValue } as @Sendable (CNAuthorizationStatus) -> Int)
    } else {
        try обработать("Contacts.CNAuthorizationStatus.rawValue(CNAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3501(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactDisplayNameOrder.familyNameFirst()", { CNContactDisplayNameOrder.familyNameFirst } as @Sendable () -> CNContactDisplayNameOrder)
    } else {
        try обработать("Contacts.CNContactDisplayNameOrder.familyNameFirst()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactDisplayNameOrder.rawValue(CNContactDisplayNameOrder)", { $0.rawValue } as @Sendable (CNContactDisplayNameOrder) -> Int)
    } else {
        try обработать("Contacts.CNContactDisplayNameOrder.rawValue(CNContactDisplayNameOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3504(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactDisplayNameOrder.init(rawValue:Int)", { CNContactDisplayNameOrder(rawValue: $0) } as @Sendable (Int) -> CNContactDisplayNameOrder?)
    } else {
        try обработать("Contacts.CNContactDisplayNameOrder.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactDisplayNameOrder.rawValue(CNContactDisplayNameOrder)", { $0.rawValue } as @Sendable (CNContactDisplayNameOrder) -> Int)
    } else {
        try обработать("Contacts.CNContactDisplayNameOrder.rawValue(CNContactDisplayNameOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3507(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactFormatterStyle.fullName()", { CNContactFormatterStyle.fullName } as @Sendable () -> CNContactFormatterStyle)
    } else {
        try обработать("Contacts.CNContactFormatterStyle.fullName()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactFormatterStyle.rawValue(CNContactFormatterStyle)", { $0.rawValue } as @Sendable (CNContactFormatterStyle) -> Int)
    } else {
        try обработать("Contacts.CNContactFormatterStyle.rawValue(CNContactFormatterStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3510(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactFormatterStyle.init(rawValue:Int)", { CNContactFormatterStyle(rawValue: $0) } as @Sendable (Int) -> CNContactFormatterStyle?)
    } else {
        try обработать("Contacts.CNContactFormatterStyle.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactFormatterStyle.rawValue(CNContactFormatterStyle)", { $0.rawValue } as @Sendable (CNContactFormatterStyle) -> Int)
    } else {
        try обработать("Contacts.CNContactFormatterStyle.rawValue(CNContactFormatterStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3513(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactSortOrder.familyName()", { CNContactSortOrder.familyName } as @Sendable () -> CNContactSortOrder)
    } else {
        try обработать("Contacts.CNContactSortOrder.familyName()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactSortOrder.rawValue(CNContactSortOrder)", { $0.rawValue } as @Sendable (CNContactSortOrder) -> Int)
    } else {
        try обработать("Contacts.CNContactSortOrder.rawValue(CNContactSortOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3516(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactSortOrder.init(rawValue:Int)", { CNContactSortOrder(rawValue: $0) } as @Sendable (Int) -> CNContactSortOrder?)
    } else {
        try обработать("Contacts.CNContactSortOrder.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactSortOrder.rawValue(CNContactSortOrder)", { $0.rawValue } as @Sendable (CNContactSortOrder) -> Int)
    } else {
        try обработать("Contacts.CNContactSortOrder.rawValue(CNContactSortOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3519(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactType.organization()", { CNContactType.organization } as @Sendable () -> CNContactType)
    } else {
        try обработать("Contacts.CNContactType.organization()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactType.rawValue(CNContactType)", { $0.rawValue } as @Sendable (CNContactType) -> Int)
    } else {
        try обработать("Contacts.CNContactType.rawValue(CNContactType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3522(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactType.init(rawValue:Int)", { CNContactType(rawValue: $0) } as @Sendable (Int) -> CNContactType?)
    } else {
        try обработать("Contacts.CNContactType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContactType.rawValue(CNContactType)", { $0.rawValue } as @Sendable (CNContactType) -> Int)
    } else {
        try обработать("Contacts.CNContactType.rawValue(CNContactType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3525(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContainerType.cardDAV()", { CNContainerType.cardDAV } as @Sendable () -> CNContainerType)
    } else {
        try обработать("Contacts.CNContainerType.cardDAV()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContainerType.rawValue(CNContainerType)", { $0.rawValue } as @Sendable (CNContainerType) -> Int)
    } else {
        try обработать("Contacts.CNContainerType.rawValue(CNContainerType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3528(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContainerType.init(rawValue:Int)", { CNContainerType(rawValue: $0) } as @Sendable (Int) -> CNContainerType?)
    } else {
        try обработать("Contacts.CNContainerType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNContainerType.rawValue(CNContainerType)", { $0.rawValue } as @Sendable (CNContainerType) -> Int)
    } else {
        try обработать("Contacts.CNContainerType.rawValue(CNContainerType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3531(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNEntityType.contacts()", { CNEntityType.contacts } as @Sendable () -> CNEntityType)
    } else {
        try обработать("Contacts.CNEntityType.contacts()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNEntityType.rawValue(CNEntityType)", { $0.rawValue } as @Sendable (CNEntityType) -> Int)
    } else {
        try обработать("Contacts.CNEntityType.rawValue(CNEntityType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3534(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNEntityType.init(rawValue:Int)", { CNEntityType(rawValue: $0) } as @Sendable (Int) -> CNEntityType?)
    } else {
        try обработать("Contacts.CNEntityType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNEntityType.rawValue(CNEntityType)", { $0.rawValue } as @Sendable (CNEntityType) -> Int)
    } else {
        try обработать("Contacts.CNEntityType.rawValue(CNEntityType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3537(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNError.Code.authorizationDenied()", { CNError.Code.authorizationDenied } as @Sendable () -> CNError.Code)
    } else {
        try обработать("Contacts.CNError.Code.authorizationDenied()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNError.Code.rawValue(CNError.Code)", { $0.rawValue } as @Sendable (CNError.Code) -> Int)
    } else {
        try обработать("Contacts.CNError.Code.rawValue(CNError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3540(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNError.Code.init(rawValue:Int)", { CNError.Code(rawValue: $0) } as @Sendable (Int) -> CNError.Code?)
    } else {
        try обработать("Contacts.CNError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNError.Code.rawValue(CNError.Code)", { $0.rawValue } as @Sendable (CNError.Code) -> Int)
    } else {
        try обработать("Contacts.CNError.Code.rawValue(CNError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3543(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNPostalAddressFormatterStyle.mailingAddress()", { CNPostalAddressFormatterStyle.mailingAddress } as @Sendable () -> CNPostalAddressFormatterStyle)
    } else {
        try обработать("Contacts.CNPostalAddressFormatterStyle.mailingAddress()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNPostalAddressFormatterStyle.rawValue(CNPostalAddressFormatterStyle)", { $0.rawValue } as @Sendable (CNPostalAddressFormatterStyle) -> Int)
    } else {
        try обработать("Contacts.CNPostalAddressFormatterStyle.rawValue(CNPostalAddressFormatterStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3546(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNPostalAddressFormatterStyle.init(rawValue:Int)", { CNPostalAddressFormatterStyle(rawValue: $0) } as @Sendable (Int) -> CNPostalAddressFormatterStyle?)
    } else {
        try обработать("Contacts.CNPostalAddressFormatterStyle.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Contacts.CNPostalAddressFormatterStyle.rawValue(CNPostalAddressFormatterStyle)", { $0.rawValue } as @Sendable (CNPostalAddressFormatterStyle) -> Int)
    } else {
        try обработать("Contacts.CNPostalAddressFormatterStyle.rawValue(CNPostalAddressFormatterStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
