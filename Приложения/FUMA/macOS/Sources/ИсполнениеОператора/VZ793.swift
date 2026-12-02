// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.
#if compiler(>=6.4) && canImport(AccessoryAccess)
// Создано генератором фум-привязки из карточек API.
import AccessoryAccess
import Foundation
import Virtualization

@available(macOS 27.3, *)

extension КаталогAPI {
    mutating func модуль793() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Virtualization.VZUSBPassthroughDeviceConfiguration.init(device:AccessoryAccess.AAUSBAccessory)", "VZUSBPassthroughDeviceConfiguration", "{ VZUSBPassthroughDeviceConfiguration(device: $0) } as @MainActor @Sendable (AccessoryAccess.AAUSBAccessory) -> VZUSBPassthroughDeviceConfiguration", { VZUSBPassthroughDeviceConfiguration(device: $0) } as @MainActor @Sendable (AccessoryAccess.AAUSBAccessory) -> VZUSBPassthroughDeviceConfiguration, зависимости: ["AccessoryAccess"], главныйАктор: true)
    }
}
#endif
