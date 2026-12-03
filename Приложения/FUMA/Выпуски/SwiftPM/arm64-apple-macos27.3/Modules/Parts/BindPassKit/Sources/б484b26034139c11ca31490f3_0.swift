// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Contacts
import Foundation
import PassKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б484b26034139c11ca31490f3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PassKit.PKContact.phoneNumber(PKContact)", "Contacts.CNPhoneNumber?", "{ $0.phoneNumber } as @MainActor @Sendable (PKContact) -> Contacts.CNPhoneNumber?", { $0.phoneNumber } as @MainActor @Sendable (PKContact) -> Contacts.CNPhoneNumber?, зависимости: ["Contacts"], главныйАктор: true)
        добавитьИзменение("PassKit.PKContact.phoneNumber(PKContact,Contacts.CNPhoneNumber?) set", "Void", "{ $0.phoneNumber = $1 } as @MainActor @Sendable (inout PKContact, Contacts.CNPhoneNumber?) -> Void", { $0.phoneNumber = $1 } as @MainActor @Sendable (inout PKContact, Contacts.CNPhoneNumber?) -> Void, зависимости: ["Contacts"], главныйАктор: true)
        добавить("PassKit.PKContact.postalAddress(PKContact)", "Contacts.CNPostalAddress?", "{ $0.postalAddress } as @MainActor @Sendable (PKContact) -> Contacts.CNPostalAddress?", { $0.postalAddress } as @MainActor @Sendable (PKContact) -> Contacts.CNPostalAddress?, зависимости: ["Contacts"], главныйАктор: true)
        добавитьИзменение("PassKit.PKContact.postalAddress(PKContact,Contacts.CNPostalAddress?) set", "Void", "{ $0.postalAddress = $1 } as @MainActor @Sendable (inout PKContact, Contacts.CNPostalAddress?) -> Void", { $0.postalAddress = $1 } as @MainActor @Sendable (inout PKContact, Contacts.CNPostalAddress?) -> Void, зависимости: ["Contacts"], главныйАктор: true)
        добавить("PassKit.PKPaymentMethod.billingAddress(PKPaymentMethod)", "Contacts.CNContact?", "{ $0.billingAddress } as @MainActor @Sendable (PKPaymentMethod) -> Contacts.CNContact?", { $0.billingAddress } as @MainActor @Sendable (PKPaymentMethod) -> Contacts.CNContact?, зависимости: ["Contacts"], главныйАктор: true)
    }
}
#endif
