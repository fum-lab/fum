// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreLocation() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreLocation.CLAccuracyAuthorization.rawValue(CLAccuracyAuthorization)", "Int", "{ $0.rawValue } as @Sendable (CLAccuracyAuthorization) -> Int", { $0.rawValue } as @Sendable (CLAccuracyAuthorization) -> Int)
        добавить("CoreLocation.CLActivityType.rawValue(CLActivityType)", "Int", "{ $0.rawValue } as @Sendable (CLActivityType) -> Int", { $0.rawValue } as @Sendable (CLActivityType) -> Int)
        добавить("CoreLocation.CLAuthorizationStatus.rawValue(CLAuthorizationStatus)", "Int32", "{ $0.rawValue } as @Sendable (CLAuthorizationStatus) -> Int32", { $0.rawValue } as @Sendable (CLAuthorizationStatus) -> Int32)
        добавить("CoreLocation.CLDeviceOrientation.rawValue(CLDeviceOrientation)", "Int32", "{ $0.rawValue } as @Sendable (CLDeviceOrientation) -> Int32", { $0.rawValue } as @Sendable (CLDeviceOrientation) -> Int32)
        добавить("CoreLocation.CLError.Code.rawValue(CLError.Code)", "Int", "{ $0.rawValue } as @Sendable (CLError.Code) -> Int", { $0.rawValue } as @Sendable (CLError.Code) -> Int)
        добавить("CoreLocation.CLProximity.rawValue(CLProximity)", "Int", "{ $0.rawValue } as @Sendable (CLProximity) -> Int", { $0.rawValue } as @Sendable (CLProximity) -> Int)
        добавить("CoreLocation.CLRegionState.rawValue(CLRegionState)", "Int", "{ $0.rawValue } as @Sendable (CLRegionState) -> Int", { $0.rawValue } as @Sendable (CLRegionState) -> Int)
    }
}
#endif
