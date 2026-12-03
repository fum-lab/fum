// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOBluetooth
import IOBluetoothUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6beaf736f663cc8c91e2c417_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOBluetoothUI.IOBluetoothObjectPushUIController.getDevice(IOBluetoothObjectPushUIController)", "IOBluetooth.IOBluetoothDevice?", "{ $0.getDevice() } as @MainActor @Sendable (IOBluetoothObjectPushUIController) -> IOBluetooth.IOBluetoothDevice?", { $0.getDevice() } as @MainActor @Sendable (IOBluetoothObjectPushUIController) -> IOBluetooth.IOBluetoothDevice?, зависимости: ["IOBluetooth"], главныйАктор: true)
    }
}
#endif
