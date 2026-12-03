// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5873543df4cf71f31239e21e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreLocation.CLAuthorizationStatus.authorized()", "CLAuthorizationStatus", "{ CLAuthorizationStatus.authorized } as @Sendable () -> CLAuthorizationStatus", { CLAuthorizationStatus.authorized } as @Sendable () -> CLAuthorizationStatus)
    }
}
#endif
