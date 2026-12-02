// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVRouting
import Foundation

extension КаталогAPI {
    mutating func б65991fadee456c4e272d0c46() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVRouting.AVCustomDeviceRoute.bluetoothIdentifier(AVCustomDeviceRoute)", "Foundation.UUID?", "{ $0.bluetoothIdentifier } as @Sendable (AVCustomDeviceRoute) -> Foundation.UUID?", { $0.bluetoothIdentifier } as @Sendable (AVCustomDeviceRoute) -> Foundation.UUID?)
        добавить("AVRouting.AVCustomRoutingActionItem.overrideTitle(AVCustomRoutingActionItem)", "String?", "{ $0.overrideTitle } as @MainActor @Sendable (AVCustomRoutingActionItem) -> String?", { $0.overrideTitle } as @MainActor @Sendable (AVCustomRoutingActionItem) -> String?, главныйАктор: true)
        добавитьИзменение("AVRouting.AVCustomRoutingActionItem.overrideTitle(AVCustomRoutingActionItem,String?) set", "Void", "{ $0.overrideTitle = $1 } as @MainActor @Sendable (inout AVCustomRoutingActionItem, String?) -> Void", { $0.overrideTitle = $1 } as @MainActor @Sendable (inout AVCustomRoutingActionItem, String?) -> Void, главныйАктор: true)
        добавить("AVRouting.AVCustomRoutingController.authorizedRoutes(AVCustomRoutingController)", "[AVCustomDeviceRoute]", "{ $0.authorizedRoutes } as @MainActor @Sendable (AVCustomRoutingController) -> [AVCustomDeviceRoute]", { $0.authorizedRoutes } as @MainActor @Sendable (AVCustomRoutingController) -> [AVCustomDeviceRoute], главныйАктор: true)
        добавить("AVRouting.AVCustomRoutingController.customActionItems(AVCustomRoutingController)", "[AVCustomRoutingActionItem]", "{ $0.customActionItems } as @MainActor @Sendable (AVCustomRoutingController) -> [AVCustomRoutingActionItem]", { $0.customActionItems } as @MainActor @Sendable (AVCustomRoutingController) -> [AVCustomRoutingActionItem], главныйАктор: true)
        добавитьИзменение("AVRouting.AVCustomRoutingController.customActionItems(AVCustomRoutingController,[AVCustomRoutingActionItem]) set", "Void", "{ $0.customActionItems = $1 } as @MainActor @Sendable (inout AVCustomRoutingController, [AVCustomRoutingActionItem]) -> Void", { $0.customActionItems = $1 } as @MainActor @Sendable (inout AVCustomRoutingController, [AVCustomRoutingActionItem]) -> Void, главныйАктор: true)
        добавить("AVRouting.AVCustomRoutingController.invalidateAuthorization(AVCustomRoutingController,AVCustomDeviceRoute)", "Void", "{ $0.invalidateAuthorization(for: $1) } as @MainActor @Sendable (AVCustomRoutingController, AVCustomDeviceRoute) -> Void", { $0.invalidateAuthorization(for: $1) } as @MainActor @Sendable (AVCustomRoutingController, AVCustomDeviceRoute) -> Void, главныйАктор: true)
        добавить("AVRouting.AVCustomRoutingController.isRouteActive(AVCustomRoutingController,AVCustomDeviceRoute)", "Bool", "{ $0.isRouteActive($1) } as @MainActor @Sendable (AVCustomRoutingController, AVCustomDeviceRoute) -> Bool", { $0.isRouteActive($1) } as @MainActor @Sendable (AVCustomRoutingController, AVCustomDeviceRoute) -> Bool, главныйАктор: true)
        добавить("AVRouting.AVCustomRoutingController.knownRouteIPs(AVCustomRoutingController)", "[AVCustomRoutingPartialIP]", "{ $0.knownRouteIPs } as @MainActor @Sendable (AVCustomRoutingController) -> [AVCustomRoutingPartialIP]", { $0.knownRouteIPs } as @MainActor @Sendable (AVCustomRoutingController) -> [AVCustomRoutingPartialIP], главныйАктор: true)
        добавитьИзменение("AVRouting.AVCustomRoutingController.knownRouteIPs(AVCustomRoutingController,[AVCustomRoutingPartialIP]) set", "Void", "{ $0.knownRouteIPs = $1 } as @MainActor @Sendable (inout AVCustomRoutingController, [AVCustomRoutingPartialIP]) -> Void", { $0.knownRouteIPs = $1 } as @MainActor @Sendable (inout AVCustomRoutingController, [AVCustomRoutingPartialIP]) -> Void, главныйАктор: true)
        добавить("AVRouting.AVCustomRoutingController.setActive(AVCustomRoutingController,Bool,AVCustomDeviceRoute)", "Void", "{ $0.setActive($1, for: $2) } as @MainActor @Sendable (AVCustomRoutingController, Bool, AVCustomDeviceRoute) -> Void", { $0.setActive($1, for: $2) } as @MainActor @Sendable (AVCustomRoutingController, Bool, AVCustomDeviceRoute) -> Void, главныйАктор: true)
        добавить("AVRouting.AVCustomRoutingEvent.reason(AVCustomRoutingEvent)", "AVCustomRoutingEventReason", "{ $0.reason } as @Sendable (AVCustomRoutingEvent) -> AVCustomRoutingEventReason", { $0.reason } as @Sendable (AVCustomRoutingEvent) -> AVCustomRoutingEventReason)
        добавить("AVRouting.AVCustomRoutingEvent.route(AVCustomRoutingEvent)", "AVCustomDeviceRoute", "{ $0.route } as @Sendable (AVCustomRoutingEvent) -> AVCustomDeviceRoute", { $0.route } as @Sendable (AVCustomRoutingEvent) -> AVCustomDeviceRoute)
        добавить("AVRouting.AVCustomRoutingPartialIP.address(AVCustomRoutingPartialIP)", "Foundation.Data", "{ $0.address } as @Sendable (AVCustomRoutingPartialIP) -> Foundation.Data", { $0.address } as @Sendable (AVCustomRoutingPartialIP) -> Foundation.Data)
        добавить("AVRouting.AVCustomRoutingPartialIP.init(address:Foundation.Data,mask:Foundation.Data)", "AVCustomRoutingPartialIP", "{ AVCustomRoutingPartialIP(address: $0, mask: $1) } as @Sendable (Foundation.Data, Foundation.Data) -> AVCustomRoutingPartialIP", { AVCustomRoutingPartialIP(address: $0, mask: $1) } as @Sendable (Foundation.Data, Foundation.Data) -> AVCustomRoutingPartialIP)
        добавить("AVRouting.AVCustomRoutingPartialIP.mask(AVCustomRoutingPartialIP)", "Foundation.Data", "{ $0.mask } as @Sendable (AVCustomRoutingPartialIP) -> Foundation.Data", { $0.mask } as @Sendable (AVCustomRoutingPartialIP) -> Foundation.Data)
    }
}
