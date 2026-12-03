// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import HealthKit
import WorkoutKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б243f09b0cdf6bff499be2a78_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WorkoutKit.CadenceRangeAlert.targetQuantityLowerBound(CadenceRangeAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantityLowerBound } as @Sendable (CadenceRangeAlert) -> HealthKit.HKQuantity", { $0.targetQuantityLowerBound } as @Sendable (CadenceRangeAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.CadenceRangeAlert.targetQuantityUpperBound(CadenceRangeAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantityUpperBound } as @Sendable (CadenceRangeAlert) -> HealthKit.HKQuantity", { $0.targetQuantityUpperBound } as @Sendable (CadenceRangeAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.CadenceThresholdAlert.targetQuantity(CadenceThresholdAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantity } as @Sendable (CadenceThresholdAlert) -> HealthKit.HKQuantity", { $0.targetQuantity } as @Sendable (CadenceThresholdAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.HeartRateRangeAlert.targetQuantityLowerBound(HeartRateRangeAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantityLowerBound } as @Sendable (HeartRateRangeAlert) -> HealthKit.HKQuantity", { $0.targetQuantityLowerBound } as @Sendable (HeartRateRangeAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.HeartRateRangeAlert.targetQuantityUpperBound(HeartRateRangeAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantityUpperBound } as @Sendable (HeartRateRangeAlert) -> HealthKit.HKQuantity", { $0.targetQuantityUpperBound } as @Sendable (HeartRateRangeAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.PowerRangeAlert.targetQuantityLowerBound(PowerRangeAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantityLowerBound } as @Sendable (PowerRangeAlert) -> HealthKit.HKQuantity", { $0.targetQuantityLowerBound } as @Sendable (PowerRangeAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.PowerRangeAlert.targetQuantityUpperBound(PowerRangeAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantityUpperBound } as @Sendable (PowerRangeAlert) -> HealthKit.HKQuantity", { $0.targetQuantityUpperBound } as @Sendable (PowerRangeAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.PowerThresholdAlert.targetQuantity(PowerThresholdAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantity } as @Sendable (PowerThresholdAlert) -> HealthKit.HKQuantity", { $0.targetQuantity } as @Sendable (PowerThresholdAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.SpeedRangeAlert.targetQuantityLowerBound(SpeedRangeAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantityLowerBound } as @Sendable (SpeedRangeAlert) -> HealthKit.HKQuantity", { $0.targetQuantityLowerBound } as @Sendable (SpeedRangeAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.SpeedRangeAlert.targetQuantityUpperBound(SpeedRangeAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantityUpperBound } as @Sendable (SpeedRangeAlert) -> HealthKit.HKQuantity", { $0.targetQuantityUpperBound } as @Sendable (SpeedRangeAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
        добавить("WorkoutKit.SpeedThresholdAlert.targetQuantity(SpeedThresholdAlert)", "HealthKit.HKQuantity", "{ $0.targetQuantity } as @Sendable (SpeedThresholdAlert) -> HealthKit.HKQuantity", { $0.targetQuantity } as @Sendable (SpeedThresholdAlert) -> HealthKit.HKQuantity, зависимости: ["HealthKit"])
    }
}
#endif
