// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IOBluetooth
import ObjectiveC

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б445d0da610583e8d742d3a90_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOBluetooth.IOBluetoothSDPDataElement.getValue(IOBluetoothSDPDataElement)", "ObjectiveC.NSObject?", "{ $0.getValue() } as @MainActor @Sendable (IOBluetoothSDPDataElement) -> ObjectiveC.NSObject?", { $0.getValue() } as @MainActor @Sendable (IOBluetoothSDPDataElement) -> ObjectiveC.NSObject?, зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
#endif
