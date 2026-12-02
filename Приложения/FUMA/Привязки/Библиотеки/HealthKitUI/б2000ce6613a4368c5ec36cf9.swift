// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import HealthKit
import HealthKitUI

extension КаталогAPI {
    mutating func б2000ce6613a4368c5ec36cf9() {
        часть0()
    }

    private mutating func часть0() {
        добавить("HealthKitUI.HKActivityRingView.activitySummary(HKActivityRingView)", "HealthKit.HKActivitySummary?", "{ $0.activitySummary } as @MainActor @Sendable (HKActivityRingView) -> HealthKit.HKActivitySummary?", { $0.activitySummary } as @MainActor @Sendable (HKActivityRingView) -> HealthKit.HKActivitySummary?, зависимости: ["HealthKit"], главныйАктор: true)
        добавитьИзменение("HealthKitUI.HKActivityRingView.activitySummary(HKActivityRingView,HealthKit.HKActivitySummary?) set", "Void", "{ $0.activitySummary = $1 } as @MainActor @Sendable (inout HKActivityRingView, HealthKit.HKActivitySummary?) -> Void", { $0.activitySummary = $1 } as @MainActor @Sendable (inout HKActivityRingView, HealthKit.HKActivitySummary?) -> Void, зависимости: ["HealthKit"], главныйАктор: true)
        добавить("HealthKitUI.HKActivityRingView.setActivitySummary(HKActivityRingView,HealthKit.HKActivitySummary?,Bool)", "Void", "{ $0.setActivitySummary($1, animated: $2) } as @MainActor @Sendable (HKActivityRingView, HealthKit.HKActivitySummary?, Bool) -> Void", { $0.setActivitySummary($1, animated: $2) } as @MainActor @Sendable (HKActivityRingView, HealthKit.HKActivitySummary?, Bool) -> Void, зависимости: ["HealthKit"], главныйАктор: true)
    }
}
