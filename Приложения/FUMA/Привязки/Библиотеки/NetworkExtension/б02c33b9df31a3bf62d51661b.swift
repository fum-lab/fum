// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network
import NetworkExtension

extension КаталогAPI {
    mutating func б02c33b9df31a3bf62d51661b() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NetworkExtension.NEHotspotHelperCommand.interface(NEHotspotHelperCommand)", "Network.NWInterface", "{ $0.interface } as @MainActor @Sendable (NEHotspotHelperCommand) -> Network.NWInterface", { $0.interface } as @MainActor @Sendable (NEHotspotHelperCommand) -> Network.NWInterface, зависимости: ["Network"], главныйАктор: true)
    }
}
