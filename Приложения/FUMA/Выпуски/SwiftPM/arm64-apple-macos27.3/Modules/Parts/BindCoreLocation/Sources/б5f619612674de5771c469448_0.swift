// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5f619612674de5771c469448_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreLocation.CLAuthorizationStatus.authorizedAlways()", "CLAuthorizationStatus", "{ CLAuthorizationStatus.authorizedAlways } as @Sendable () -> CLAuthorizationStatus", { CLAuthorizationStatus.authorizedAlways } as @Sendable () -> CLAuthorizationStatus)
        добавить("CoreLocation.CLRegion.identifier(CLRegion)", "String", "{ $0.identifier } as @MainActor @Sendable (CLRegion) -> String", { $0.identifier } as @MainActor @Sendable (CLRegion) -> String, главныйАктор: true)
        добавить("CoreLocation.CLRegion.init(coder:Foundation.NSCoder)", "CLRegion?", "{ CLRegion(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CLRegion?", { CLRegion(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CLRegion?, главныйАктор: true)
        добавить("CoreLocation.CLRegion.notifyOnEntry(CLRegion)", "Bool", "{ $0.notifyOnEntry } as @MainActor @Sendable (CLRegion) -> Bool", { $0.notifyOnEntry } as @MainActor @Sendable (CLRegion) -> Bool, главныйАктор: true)
        добавитьИзменение("CoreLocation.CLRegion.notifyOnEntry(CLRegion,Bool) set", "Void", "{ $0.notifyOnEntry = $1 } as @MainActor @Sendable (inout CLRegion, Bool) -> Void", { $0.notifyOnEntry = $1 } as @MainActor @Sendable (inout CLRegion, Bool) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLRegion.notifyOnExit(CLRegion)", "Bool", "{ $0.notifyOnExit } as @MainActor @Sendable (CLRegion) -> Bool", { $0.notifyOnExit } as @MainActor @Sendable (CLRegion) -> Bool, главныйАктор: true)
        добавитьИзменение("CoreLocation.CLRegion.notifyOnExit(CLRegion,Bool) set", "Void", "{ $0.notifyOnExit = $1 } as @MainActor @Sendable (inout CLRegion, Bool) -> Void", { $0.notifyOnExit = $1 } as @MainActor @Sendable (inout CLRegion, Bool) -> Void, главныйАктор: true)
    }
}
#endif
