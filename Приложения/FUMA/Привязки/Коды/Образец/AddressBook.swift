// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AddressBook
import Foundation

@MainActor func примерAddressBook(_ значения: inout [String: String]) {
    значения["AddressBook.ABPeoplePickerSelectionBehavior.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ABPeoplePickerSelectionBehavior(rawValue: n).rawValue }
}
