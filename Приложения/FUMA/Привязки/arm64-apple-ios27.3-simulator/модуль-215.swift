// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeviceDiscoveryUI
import Foundation

extension КаталогAPI {
    mutating func модуль215() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeviceDiscoveryUI.DDDevicePairingAccess.default()", "DDDevicePairingAccess", "{ DDDevicePairingAccess.default } as @MainActor @Sendable () -> DDDevicePairingAccess", { DDDevicePairingAccess.default } as @MainActor @Sendable () -> DDDevicePairingAccess, главныйАктор: true)
        добавить("DeviceDiscoveryUI.DDDevicePairingAccess.permanent()", "DDDevicePairingAccess", "{ DDDevicePairingAccess.permanent } as @MainActor @Sendable () -> DDDevicePairingAccess", { DDDevicePairingAccess.permanent } as @MainActor @Sendable () -> DDDevicePairingAccess, главныйАктор: true)
        добавить("DeviceDiscoveryUI.DDDevicePairingViewController.viewDidLoad(DDDevicePairingViewController)", "Void", "{ $0.viewDidLoad() } as @MainActor @Sendable (DDDevicePairingViewController) -> Void", { $0.viewDidLoad() } as @MainActor @Sendable (DDDevicePairingViewController) -> Void, главныйАктор: true)
    }
}
