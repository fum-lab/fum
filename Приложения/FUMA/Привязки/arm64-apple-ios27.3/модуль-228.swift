// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeviceDiscoveryUI
import Foundation
import Network

extension КаталогAPI {
    mutating func модуль228() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("DeviceDiscoveryUI.DDDevicePickerViewController.endpoint(DDDevicePickerViewController) async throws", "Network.NWEndpoint", "{ try await $0.endpoint } as @Sendable (DDDevicePickerViewController) async throws -> Network.NWEndpoint", { try await $0.endpoint } as @Sendable (DDDevicePickerViewController) async throws -> Network.NWEndpoint, зависимости: ["Network"])
    }
}
