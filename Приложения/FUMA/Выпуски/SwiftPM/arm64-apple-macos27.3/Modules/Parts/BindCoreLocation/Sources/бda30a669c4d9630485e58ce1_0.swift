// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бda30a669c4d9630485e58ce1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreLocation.CLLocationManager.activityType(CLLocationManager)", "CLActivityType", "{ $0.activityType } as @MainActor @Sendable (CLLocationManager) -> CLActivityType", { $0.activityType } as @MainActor @Sendable (CLLocationManager) -> CLActivityType, главныйАктор: true)
        добавитьИзменение("CoreLocation.CLLocationManager.activityType(CLLocationManager,CLActivityType) set", "Void", "{ $0.activityType = $1 } as @MainActor @Sendable (inout CLLocationManager, CLActivityType) -> Void", { $0.activityType = $1 } as @MainActor @Sendable (inout CLLocationManager, CLActivityType) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.headingAvailable()", "Bool", "{ CLLocationManager.headingAvailable() } as @Sendable () -> Bool", { CLLocationManager.headingAvailable() } as @Sendable () -> Bool)
        добавить("CoreLocation.CLLocationManager.isAuthorizedForWidgetUpdates(CLLocationManager)", "Bool", "{ $0.isAuthorizedForWidgetUpdates } as @MainActor @Sendable (CLLocationManager) -> Bool", { $0.isAuthorizedForWidgetUpdates } as @MainActor @Sendable (CLLocationManager) -> Bool, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.isRangingAvailable()", "Bool", "{ CLLocationManager.isRangingAvailable() } as @Sendable () -> Bool", { CLLocationManager.isRangingAvailable() } as @Sendable () -> Bool)
        добавить("CoreLocation.CLLocationManager.pausesLocationUpdatesAutomatically(CLLocationManager)", "Bool", "{ $0.pausesLocationUpdatesAutomatically } as @MainActor @Sendable (CLLocationManager) -> Bool", { $0.pausesLocationUpdatesAutomatically } as @MainActor @Sendable (CLLocationManager) -> Bool, главныйАктор: true)
        добавитьИзменение("CoreLocation.CLLocationManager.pausesLocationUpdatesAutomatically(CLLocationManager,Bool) set", "Void", "{ $0.pausesLocationUpdatesAutomatically = $1 } as @MainActor @Sendable (inout CLLocationManager, Bool) -> Void", { $0.pausesLocationUpdatesAutomatically = $1 } as @MainActor @Sendable (inout CLLocationManager, Bool) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLLocationManager.significantLocationChangeMonitoringAvailable()", "Bool", "{ CLLocationManager.significantLocationChangeMonitoringAvailable() } as @Sendable () -> Bool", { CLLocationManager.significantLocationChangeMonitoringAvailable() } as @Sendable () -> Bool)
        добавить("CoreLocation.CLLocationManager.startUpdatingLocation(CLLocationManager)", "Void", "{ $0.startUpdatingLocation() } as @MainActor @Sendable (CLLocationManager) -> Void", { $0.startUpdatingLocation() } as @MainActor @Sendable (CLLocationManager) -> Void, главныйАктор: true)
        добавить("CoreLocation.kCLErrorUserInfoAlternateRegionKey() get", "String", "{ CoreLocation.kCLErrorUserInfoAlternateRegionKey } as @Sendable () -> String", { CoreLocation.kCLErrorUserInfoAlternateRegionKey } as @Sendable () -> String)
    }
}
#endif
