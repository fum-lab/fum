// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOBluetooth
import IOKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б811e4d6266c8b2e629355080_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOBluetooth.BluetoothHCIInquiryResults.count(BluetoothHCIInquiryResults)", "IOKit.IOItemCount", "{ $0.count } as @Sendable (BluetoothHCIInquiryResults) -> IOKit.IOItemCount", { $0.count } as @Sendable (BluetoothHCIInquiryResults) -> IOKit.IOItemCount, зависимости: ["IOKit"])
        добавить("IOBluetooth.BluetoothHCIInquiryWithRSSIResults.count(BluetoothHCIInquiryWithRSSIResults)", "IOKit.IOItemCount", "{ $0.count } as @Sendable (BluetoothHCIInquiryWithRSSIResults) -> IOKit.IOItemCount", { $0.count } as @Sendable (BluetoothHCIInquiryWithRSSIResults) -> IOKit.IOItemCount, зависимости: ["IOKit"])
        добавить("IOBluetooth.IOBluetoothDeviceSearchAttributes.deviceAttributeCount(IOBluetoothDeviceSearchAttributes)", "IOKit.IOItemCount", "{ $0.deviceAttributeCount } as @MainActor @Sendable (IOBluetoothDeviceSearchAttributes) -> IOKit.IOItemCount", { $0.deviceAttributeCount } as @MainActor @Sendable (IOBluetoothDeviceSearchAttributes) -> IOKit.IOItemCount, зависимости: ["IOKit"], главныйАктор: true)
        добавить("IOBluetooth.IOBluetoothDeviceSearchAttributes.maxResults(IOBluetoothDeviceSearchAttributes)", "IOKit.IOItemCount", "{ $0.maxResults } as @MainActor @Sendable (IOBluetoothDeviceSearchAttributes) -> IOKit.IOItemCount", { $0.maxResults } as @MainActor @Sendable (IOBluetoothDeviceSearchAttributes) -> IOKit.IOItemCount, зависимости: ["IOKit"], главныйАктор: true)
    }
}
#endif
