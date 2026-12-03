// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import PassKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыPassKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("PassKit.PKAddIdentityDocumentType.rawValue(PKAddIdentityDocumentType)", "Int", "{ $0.rawValue } as @Sendable (PKAddIdentityDocumentType) -> Int", { $0.rawValue } as @Sendable (PKAddIdentityDocumentType) -> Int)
        добавить("PassKit.PKAddPaymentPassError.rawValue(PKAddPaymentPassError)", "Int", "{ $0.rawValue } as @Sendable (PKAddPaymentPassError) -> Int", { $0.rawValue } as @Sendable (PKAddPaymentPassError) -> Int)
        добавить("PassKit.PKAddPaymentPassStyle.rawValue(PKAddPaymentPassStyle)", "Int", "{ $0.rawValue } as @Sendable (PKAddPaymentPassStyle) -> Int", { $0.rawValue } as @Sendable (PKAddPaymentPassStyle) -> Int)
        добавить("PassKit.PKAddSecureElementPassError.Code.rawValue(PKAddSecureElementPassError.Code)", "Int", "{ $0.rawValue } as @Sendable (PKAddSecureElementPassError.Code) -> Int", { $0.rawValue } as @Sendable (PKAddSecureElementPassError.Code) -> Int)
        добавить("PassKit.PKAddShareablePassConfigurationPrimaryAction.rawValue(PKAddShareablePassConfigurationPrimaryAction)", "UInt", "{ $0.rawValue } as @Sendable (PKAddShareablePassConfigurationPrimaryAction) -> UInt", { $0.rawValue } as @Sendable (PKAddShareablePassConfigurationPrimaryAction) -> UInt)
        добавить("PassKit.PKAddressField.rawValue(PKAddressField)", "UInt", "{ $0.rawValue } as @Sendable (PKAddressField) -> UInt", { $0.rawValue } as @Sendable (PKAddressField) -> UInt)
        добавить("PassKit.PKApplePayLaterAvailability.rawValue(PKApplePayLaterAvailability)", "Int", "{ $0.rawValue } as @Sendable (PKApplePayLaterAvailability) -> Int", { $0.rawValue } as @Sendable (PKApplePayLaterAvailability) -> Int)
        добавить("PassKit.PKAutomaticPassPresentationSuppressionResult.rawValue(PKAutomaticPassPresentationSuppressionResult)", "UInt", "{ $0.rawValue } as @Sendable (PKAutomaticPassPresentationSuppressionResult) -> UInt", { $0.rawValue } as @Sendable (PKAutomaticPassPresentationSuppressionResult) -> UInt)
        добавить("PassKit.PKBarcodeEventConfigurationDataType.rawValue(PKBarcodeEventConfigurationDataType)", "Int", "{ $0.rawValue } as @Sendable (PKBarcodeEventConfigurationDataType) -> Int", { $0.rawValue } as @Sendable (PKBarcodeEventConfigurationDataType) -> Int)
        добавить("PassKit.PKContactField.rawValue(PKContactField)", "String", "{ $0.rawValue } as @Sendable (PKContactField) -> String", { $0.rawValue } as @Sendable (PKContactField) -> String)
        добавить("PassKit.PKDisbursementError.Code.rawValue(PKDisbursementError.Code)", "Int", "{ $0.rawValue } as @Sendable (PKDisbursementError.Code) -> Int", { $0.rawValue } as @Sendable (PKDisbursementError.Code) -> Int)
        добавить("PassKit.PKDisbursementErrorKey.rawValue(PKDisbursementErrorKey)", "String", "{ $0.rawValue } as @Sendable (PKDisbursementErrorKey) -> String", { $0.rawValue } as @Sendable (PKDisbursementErrorKey) -> String)
        добавить("PassKit.PKEncryptionScheme.rawValue(PKEncryptionScheme)", "String", "{ $0.rawValue } as @Sendable (PKEncryptionScheme) -> String", { $0.rawValue } as @Sendable (PKEncryptionScheme) -> String)
        добавить("PassKit.PKMerchantCapability.rawValue(PKMerchantCapability)", "UInt", "{ $0.rawValue } as @Sendable (PKMerchantCapability) -> UInt", { $0.rawValue } as @Sendable (PKMerchantCapability) -> UInt)
        добавить("PassKit.PKPassKitError.Code.rawValue(PKPassKitError.Code)", "Int", "{ $0.rawValue } as @Sendable (PKPassKitError.Code) -> Int", { $0.rawValue } as @Sendable (PKPassKitError.Code) -> Int)
        добавить("PassKit.PKPassLibrary.AuthorizationStatus.rawValue(PKPassLibrary.AuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (PKPassLibrary.AuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (PKPassLibrary.AuthorizationStatus) -> Int)
        добавить("PassKit.PKPassLibrary.Capability.rawValue(PKPassLibrary.Capability)", "Int", "{ $0.rawValue } as @Sendable (PKPassLibrary.Capability) -> Int", { $0.rawValue } as @Sendable (PKPassLibrary.Capability) -> Int)
        добавить("PassKit.PKPassLibraryAddPassesStatus.rawValue(PKPassLibraryAddPassesStatus)", "Int", "{ $0.rawValue } as @Sendable (PKPassLibraryAddPassesStatus) -> Int", { $0.rawValue } as @Sendable (PKPassLibraryAddPassesStatus) -> Int)
        добавить("PassKit.PKPassLibraryNotificationKey.rawValue(PKPassLibraryNotificationKey)", "String", "{ $0.rawValue } as @Sendable (PKPassLibraryNotificationKey) -> String", { $0.rawValue } as @Sendable (PKPassLibraryNotificationKey) -> String)
        добавить("PassKit.PKPassLibraryNotificationName.rawValue(PKPassLibraryNotificationName)", "String", "{ $0.rawValue } as @Sendable (PKPassLibraryNotificationName) -> String", { $0.rawValue } as @Sendable (PKPassLibraryNotificationName) -> String)
        добавить("PassKit.PKPassType.rawValue(PKPassType)", "UInt", "{ $0.rawValue } as @Sendable (PKPassType) -> UInt", { $0.rawValue } as @Sendable (PKPassType) -> UInt)
        добавить("PassKit.PKPaymentAuthorizationStatus.rawValue(PKPaymentAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (PKPaymentAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (PKPaymentAuthorizationStatus) -> Int)
        добавить("PassKit.PKPaymentButtonStyle.rawValue(PKPaymentButtonStyle)", "Int", "{ $0.rawValue } as @Sendable (PKPaymentButtonStyle) -> Int", { $0.rawValue } as @Sendable (PKPaymentButtonStyle) -> Int)
        добавить("PassKit.PKPaymentButtonType.rawValue(PKPaymentButtonType)", "Int", "{ $0.rawValue } as @Sendable (PKPaymentButtonType) -> Int", { $0.rawValue } as @Sendable (PKPaymentButtonType) -> Int)
        добавить("PassKit.PKPaymentError.Code.rawValue(PKPaymentError.Code)", "Int", "{ $0.rawValue } as @Sendable (PKPaymentError.Code) -> Int", { $0.rawValue } as @Sendable (PKPaymentError.Code) -> Int)
        добавить("PassKit.PKPaymentErrorKey.rawValue(PKPaymentErrorKey)", "String", "{ $0.rawValue } as @Sendable (PKPaymentErrorKey) -> String", { $0.rawValue } as @Sendable (PKPaymentErrorKey) -> String)
        добавить("PassKit.PKPaymentMethodType.rawValue(PKPaymentMethodType)", "UInt", "{ $0.rawValue } as @Sendable (PKPaymentMethodType) -> UInt", { $0.rawValue } as @Sendable (PKPaymentMethodType) -> UInt)
        добавить("PassKit.PKPaymentNetwork.rawValue(PKPaymentNetwork)", "String", "{ $0.rawValue } as @Sendable (PKPaymentNetwork) -> String", { $0.rawValue } as @Sendable (PKPaymentNetwork) -> String)
        добавить("PassKit.PKPaymentSummaryItemType.rawValue(PKPaymentSummaryItemType)", "UInt", "{ $0.rawValue } as @Sendable (PKPaymentSummaryItemType) -> UInt", { $0.rawValue } as @Sendable (PKPaymentSummaryItemType) -> UInt)
        добавить("PassKit.PKRadioTechnology.rawValue(PKRadioTechnology)", "UInt", "{ $0.rawValue } as @Sendable (PKRadioTechnology) -> UInt", { $0.rawValue } as @Sendable (PKRadioTechnology) -> UInt)
        добавить("PassKit.PKSecureElementPass.PassActivationState.rawValue(PKSecureElementPass.PassActivationState)", "Int", "{ $0.rawValue } as @Sendable (PKSecureElementPass.PassActivationState) -> Int", { $0.rawValue } as @Sendable (PKSecureElementPass.PassActivationState) -> Int)
        добавить("PassKit.PKShareSecureElementPassError.Code.rawValue(PKShareSecureElementPassError.Code)", "Int", "{ $0.rawValue } as @Sendable (PKShareSecureElementPassError.Code) -> Int", { $0.rawValue } as @Sendable (PKShareSecureElementPassError.Code) -> Int)
        добавить("PassKit.PKShippingContactEditingMode.rawValue(PKShippingContactEditingMode)", "UInt", "{ $0.rawValue } as @Sendable (PKShippingContactEditingMode) -> UInt", { $0.rawValue } as @Sendable (PKShippingContactEditingMode) -> UInt)
        добавить("PassKit.PKShippingType.rawValue(PKShippingType)", "UInt", "{ $0.rawValue } as @Sendable (PKShippingType) -> UInt", { $0.rawValue } as @Sendable (PKShippingType) -> UInt)
        добавить("PassKit.PKStoredValuePassBalance.BalanceType.rawValue(PKStoredValuePassBalance.BalanceType)", "String", "{ $0.rawValue } as @Sendable (PKStoredValuePassBalance.BalanceType) -> String", { $0.rawValue } as @Sendable (PKStoredValuePassBalance.BalanceType) -> String)
        добавить("PassKit.PKVehicleConnectionErrorCode.rawValue(PKVehicleConnectionErrorCode)", "Int", "{ $0.rawValue } as @Sendable (PKVehicleConnectionErrorCode) -> Int", { $0.rawValue } as @Sendable (PKVehicleConnectionErrorCode) -> Int)
        добавить("PassKit.PKVehicleConnectionSessionConnectionState.rawValue(PKVehicleConnectionSessionConnectionState)", "Int", "{ $0.rawValue } as @Sendable (PKVehicleConnectionSessionConnectionState) -> Int", { $0.rawValue } as @Sendable (PKVehicleConnectionSessionConnectionState) -> Int)
    }
}
#endif
