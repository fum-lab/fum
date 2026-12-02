// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ExternalAccessory
import Foundation

extension КаталогAPI {
    mutating func б58d097edce2e4bd716f876ea() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessoryBrowser.startSearchingForUnconfiguredAccessories(EAWiFiUnconfiguredAccessoryBrowser,Foundation.NSPredicate?)", "Void", "{ $0.startSearchingForUnconfiguredAccessories(matching: $1) } as @MainActor @Sendable (EAWiFiUnconfiguredAccessoryBrowser, Foundation.NSPredicate?) -> Void", { $0.startSearchingForUnconfiguredAccessories(matching: $1) } as @MainActor @Sendable (EAWiFiUnconfiguredAccessoryBrowser, Foundation.NSPredicate?) -> Void, главныйАктор: true)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessoryBrowser.stopSearchingForUnconfiguredAccessories(EAWiFiUnconfiguredAccessoryBrowser)", "Void", "{ $0.stopSearchingForUnconfiguredAccessories() } as @MainActor @Sendable (EAWiFiUnconfiguredAccessoryBrowser) -> Void", { $0.stopSearchingForUnconfiguredAccessories() } as @MainActor @Sendable (EAWiFiUnconfiguredAccessoryBrowser) -> Void, главныйАктор: true)
    }
}
