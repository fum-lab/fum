// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import HealthKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5a938ee9246523294f5f3f1a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("HealthKit.HKLiveWorkoutBuilder.currentWorkoutActivity(HKLiveWorkoutBuilder)", "HKWorkoutActivity?", "{ $0.currentWorkoutActivity } as @Sendable (HKLiveWorkoutBuilder) -> HKWorkoutActivity?", { $0.currentWorkoutActivity } as @Sendable (HKLiveWorkoutBuilder) -> HKWorkoutActivity?)
        добавить("HealthKit.HKLiveWorkoutBuilder.dataSource(HKLiveWorkoutBuilder)", "HKLiveWorkoutDataSource?", "{ $0.dataSource } as @Sendable (HKLiveWorkoutBuilder) -> HKLiveWorkoutDataSource?", { $0.dataSource } as @Sendable (HKLiveWorkoutBuilder) -> HKLiveWorkoutDataSource?)
        добавитьИзменение("HealthKit.HKLiveWorkoutBuilder.dataSource(HKLiveWorkoutBuilder,HKLiveWorkoutDataSource?) set", "Void", "{ $0.dataSource = $1 } as @Sendable (inout HKLiveWorkoutBuilder, HKLiveWorkoutDataSource?) -> Void", { $0.dataSource = $1 } as @Sendable (inout HKLiveWorkoutBuilder, HKLiveWorkoutDataSource?) -> Void)
        добавить("HealthKit.HKLiveWorkoutBuilder.shouldCollectWorkoutEvents(HKLiveWorkoutBuilder)", "Bool", "{ $0.shouldCollectWorkoutEvents } as @Sendable (HKLiveWorkoutBuilder) -> Bool", { $0.shouldCollectWorkoutEvents } as @Sendable (HKLiveWorkoutBuilder) -> Bool)
        добавитьИзменение("HealthKit.HKLiveWorkoutBuilder.shouldCollectWorkoutEvents(HKLiveWorkoutBuilder,Bool) set", "Void", "{ $0.shouldCollectWorkoutEvents = $1 } as @Sendable (inout HKLiveWorkoutBuilder, Bool) -> Void", { $0.shouldCollectWorkoutEvents = $1 } as @Sendable (inout HKLiveWorkoutBuilder, Bool) -> Void)
        добавить("HealthKit.HKLiveWorkoutBuilder.workoutSession(HKLiveWorkoutBuilder)", "HKWorkoutSession?", "{ $0.workoutSession } as @Sendable (HKLiveWorkoutBuilder) -> HKWorkoutSession?", { $0.workoutSession } as @Sendable (HKLiveWorkoutBuilder) -> HKWorkoutSession?)
        добавить("HealthKit.HKLiveWorkoutDataSource.disableCollection(HKLiveWorkoutDataSource,HKQuantityType)", "Void", "{ $0.disableCollection(for: $1) } as @Sendable (HKLiveWorkoutDataSource, HKQuantityType) -> Void", { $0.disableCollection(for: $1) } as @Sendable (HKLiveWorkoutDataSource, HKQuantityType) -> Void)
        добавить("HealthKit.HKLiveWorkoutDataSource.enableCollection(HKLiveWorkoutDataSource,HKQuantityType,Foundation.NSPredicate?)", "Void", "{ $0.enableCollection(for: $1, predicate: $2) } as @MainActor @Sendable (HKLiveWorkoutDataSource, HKQuantityType, Foundation.NSPredicate?) -> Void", { $0.enableCollection(for: $1, predicate: $2) } as @MainActor @Sendable (HKLiveWorkoutDataSource, HKQuantityType, Foundation.NSPredicate?) -> Void, главныйАктор: true)
        добавить("HealthKit.HKLiveWorkoutDataSource.init(healthStore:HKHealthStore,workoutConfiguration:HKWorkoutConfiguration?)", "HKLiveWorkoutDataSource", "{ HKLiveWorkoutDataSource(healthStore: $0, workoutConfiguration: $1) } as @MainActor @Sendable (HKHealthStore, HKWorkoutConfiguration?) -> HKLiveWorkoutDataSource", { HKLiveWorkoutDataSource(healthStore: $0, workoutConfiguration: $1) } as @MainActor @Sendable (HKHealthStore, HKWorkoutConfiguration?) -> HKLiveWorkoutDataSource, главныйАктор: true)
        добавить("HealthKit.HKLiveWorkoutDataSource.typesToCollect(HKLiveWorkoutDataSource)", "Set<HKQuantityType>", "{ $0.typesToCollect } as @Sendable (HKLiveWorkoutDataSource) -> Set<HKQuantityType>", { $0.typesToCollect } as @Sendable (HKLiveWorkoutDataSource) -> Set<HKQuantityType>)
        добавить("HealthKit.HKLiveWorkoutZoneUpdate.lastSampleProcessedDate(HKLiveWorkoutZoneUpdate)", "Foundation.Date?", "{ $0.lastSampleProcessedDate } as @Sendable (HKLiveWorkoutZoneUpdate) -> Foundation.Date?", { $0.lastSampleProcessedDate } as @Sendable (HKLiveWorkoutZoneUpdate) -> Foundation.Date?)
    }
}
#endif
