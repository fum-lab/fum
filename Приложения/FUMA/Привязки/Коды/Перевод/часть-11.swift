// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AddressBook
import Foundation
@MainActor func часть1305(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AddressBook.ABPeoplePickerSelectionBehavior.init(rawValue:UInt32)", { ABPeoplePickerSelectionBehavior(rawValue: $0) } as @Sendable (UInt32) -> ABPeoplePickerSelectionBehavior)
    } else {
        try обработать("AddressBook.ABPeoplePickerSelectionBehavior.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AddressBook.ABPeoplePickerSelectionBehavior.rawValue(ABPeoplePickerSelectionBehavior)", { $0.rawValue } as @Sendable (ABPeoplePickerSelectionBehavior) -> UInt32)
    } else {
        try обработать("AddressBook.ABPeoplePickerSelectionBehavior.rawValue(ABPeoplePickerSelectionBehavior)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
