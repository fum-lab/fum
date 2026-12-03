// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AddressBook
import CoreFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б416af763e9b3f59a3cae56a8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AddressBook.ABAddPropertiesAndTypes(ABAddressBookRef,CoreFoundation.CFString,CoreFoundation.CFDictionary)", "CoreFoundation.CFIndex", "AddressBook.ABAddPropertiesAndTypes as @MainActor @Sendable (ABAddressBookRef, CoreFoundation.CFString, CoreFoundation.CFDictionary) -> CoreFoundation.CFIndex", AddressBook.ABAddPropertiesAndTypes as @MainActor @Sendable (ABAddressBookRef, CoreFoundation.CFString, CoreFoundation.CFDictionary) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("AddressBook.ABCancelLoadingImageDataForTag(CoreFoundation.CFIndex)", "Void", "AddressBook.ABCancelLoadingImageDataForTag as @Sendable (CoreFoundation.CFIndex) -> Void", AddressBook.ABCancelLoadingImageDataForTag as @Sendable (CoreFoundation.CFIndex) -> Void, зависимости: ["CoreFoundation"])
        добавить("AddressBook.ABGroupSetDistributionIdentifier(ABGroupRef,ABPersonRef,CoreFoundation.CFString,CoreFoundation.CFString)", "Bool", "AddressBook.ABGroupSetDistributionIdentifier as @MainActor @Sendable (ABGroupRef, ABPersonRef, CoreFoundation.CFString, CoreFoundation.CFString) -> Bool", AddressBook.ABGroupSetDistributionIdentifier as @MainActor @Sendable (ABGroupRef, ABPersonRef, CoreFoundation.CFString, CoreFoundation.CFString) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("AddressBook.ABMultiValueCount(ABMultiValueRef)", "CoreFoundation.CFIndex", "AddressBook.ABMultiValueCount as @MainActor @Sendable (ABMultiValueRef) -> CoreFoundation.CFIndex", AddressBook.ABMultiValueCount as @MainActor @Sendable (ABMultiValueRef) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("AddressBook.ABMultiValueIndexForIdentifier(ABMultiValueRef,CoreFoundation.CFString)", "CoreFoundation.CFIndex", "AddressBook.ABMultiValueIndexForIdentifier as @MainActor @Sendable (ABMultiValueRef, CoreFoundation.CFString) -> CoreFoundation.CFIndex", AddressBook.ABMultiValueIndexForIdentifier as @MainActor @Sendable (ABMultiValueRef, CoreFoundation.CFString) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("AddressBook.ABMultiValueRemove(ABMutableMultiValueRef,CoreFoundation.CFIndex)", "Bool", "AddressBook.ABMultiValueRemove as @MainActor @Sendable (ABMutableMultiValueRef, CoreFoundation.CFIndex) -> Bool", AddressBook.ABMultiValueRemove as @MainActor @Sendable (ABMutableMultiValueRef, CoreFoundation.CFIndex) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("AddressBook.ABMultiValueReplaceLabel(ABMutableMultiValueRef,CoreFoundation.CFString,CoreFoundation.CFIndex)", "Bool", "AddressBook.ABMultiValueReplaceLabel as @MainActor @Sendable (ABMutableMultiValueRef, CoreFoundation.CFString, CoreFoundation.CFIndex) -> Bool", AddressBook.ABMultiValueReplaceLabel as @MainActor @Sendable (ABMutableMultiValueRef, CoreFoundation.CFString, CoreFoundation.CFIndex) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("AddressBook.ABMultiValueSetPrimaryIdentifier(ABMutableMultiValueRef,CoreFoundation.CFString)", "Bool", "AddressBook.ABMultiValueSetPrimaryIdentifier as @MainActor @Sendable (ABMutableMultiValueRef, CoreFoundation.CFString) -> Bool", AddressBook.ABMultiValueSetPrimaryIdentifier as @MainActor @Sendable (ABMutableMultiValueRef, CoreFoundation.CFString) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("AddressBook.ABPersonSetImageData(ABPersonRef,CoreFoundation.CFData)", "Bool", "AddressBook.ABPersonSetImageData as @MainActor @Sendable (ABPersonRef, CoreFoundation.CFData) -> Bool", AddressBook.ABPersonSetImageData as @MainActor @Sendable (ABPersonRef, CoreFoundation.CFData) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("AddressBook.ABRemoveProperties(ABAddressBookRef,CoreFoundation.CFString,CoreFoundation.CFArray)", "CoreFoundation.CFIndex", "AddressBook.ABRemoveProperties as @MainActor @Sendable (ABAddressBookRef, CoreFoundation.CFString, CoreFoundation.CFArray) -> CoreFoundation.CFIndex", AddressBook.ABRemoveProperties as @MainActor @Sendable (ABAddressBookRef, CoreFoundation.CFString, CoreFoundation.CFArray) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
