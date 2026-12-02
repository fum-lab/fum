// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Contacts
import Foundation
import ProximityReader

extension КаталогAPI {
    mutating func б806a8621b1853a64e6aacdc9() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ProximityReader.CustomerEngagement.Address.phoneNumber(CustomerEngagement.Address)", "Contacts.CNPhoneNumber?", "{ $0.phoneNumber } as @MainActor @Sendable (CustomerEngagement.Address) -> Contacts.CNPhoneNumber?", { $0.phoneNumber } as @MainActor @Sendable (CustomerEngagement.Address) -> Contacts.CNPhoneNumber?, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ProximityReader.CustomerEngagement.Address.postalAddress(CustomerEngagement.Address)", "Contacts.CNPostalAddress", "{ $0.postalAddress } as @Sendable (CustomerEngagement.Address) -> Contacts.CNPostalAddress", { $0.postalAddress } as @Sendable (CustomerEngagement.Address) -> Contacts.CNPostalAddress, зависимости: ["Contacts"])
        добавить("ProximityReader.CustomerEngagement.CustomerInfo.phoneNumber(CustomerEngagement.CustomerInfo)", "Contacts.CNPhoneNumber?", "{ $0.phoneNumber } as @MainActor @Sendable (CustomerEngagement.CustomerInfo) -> Contacts.CNPhoneNumber?", { $0.phoneNumber } as @MainActor @Sendable (CustomerEngagement.CustomerInfo) -> Contacts.CNPhoneNumber?, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ProximityReader.CustomerEngagement.SignUp.phoneNumber(CustomerEngagement.SignUp)", "Contacts.CNPhoneNumber?", "{ $0.phoneNumber } as @MainActor @Sendable (CustomerEngagement.SignUp) -> Contacts.CNPhoneNumber?", { $0.phoneNumber } as @MainActor @Sendable (CustomerEngagement.SignUp) -> Contacts.CNPhoneNumber?, зависимости: ["Contacts"], главныйАктор: true)
        добавить("ProximityReader.MobileDriversLicenseDataRequest.Response.DocumentElements.address(MobileDriversLicenseDataRequest.Response.DocumentElements)", "Contacts.CNPostalAddress?", "{ $0.address } as @Sendable (MobileDriversLicenseDataRequest.Response.DocumentElements) -> Contacts.CNPostalAddress?", { $0.address } as @Sendable (MobileDriversLicenseDataRequest.Response.DocumentElements) -> Contacts.CNPostalAddress?, зависимости: ["Contacts"])
        добавить("ProximityReader.MobilePhotoIDDataRequest.Response.DocumentElements.address(MobilePhotoIDDataRequest.Response.DocumentElements)", "Contacts.CNPostalAddress?", "{ $0.address } as @Sendable (MobilePhotoIDDataRequest.Response.DocumentElements) -> Contacts.CNPostalAddress?", { $0.address } as @Sendable (MobilePhotoIDDataRequest.Response.DocumentElements) -> Contacts.CNPostalAddress?, зависимости: ["Contacts"])
    }
}
