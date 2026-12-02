// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import HomeKit

extension КаталогAPI {
    mutating func модуль293() {
        часть0()
    }

    private mutating func часть0() {
        добавить("HomeKit.HMLocationEvent.init(region:CoreLocation.CLRegion)", "HMLocationEvent", "{ HMLocationEvent(region: $0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> HMLocationEvent", { HMLocationEvent(region: $0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> HMLocationEvent, зависимости: ["CoreLocation"], главныйАктор: true)
        добавить("HomeKit.HMLocationEvent.region(HMLocationEvent)", "CoreLocation.CLRegion?", "{ $0.region } as @MainActor @Sendable (HMLocationEvent) -> CoreLocation.CLRegion?", { $0.region } as @MainActor @Sendable (HMLocationEvent) -> CoreLocation.CLRegion?, зависимости: ["CoreLocation"], главныйАктор: true)
        добавить("HomeKit.HMMutableLocationEvent.region(HMMutableLocationEvent)", "CoreLocation.CLRegion?", "{ $0.region } as @MainActor @Sendable (HMMutableLocationEvent) -> CoreLocation.CLRegion?", { $0.region } as @MainActor @Sendable (HMMutableLocationEvent) -> CoreLocation.CLRegion?, зависимости: ["CoreLocation"], главныйАктор: true)
        добавитьИзменение("HomeKit.HMMutableLocationEvent.region(HMMutableLocationEvent,CoreLocation.CLRegion?) set", "Void", "{ $0.region = $1 } as @MainActor @Sendable (inout HMMutableLocationEvent, CoreLocation.CLRegion?) -> Void", { $0.region = $1 } as @MainActor @Sendable (inout HMMutableLocationEvent, CoreLocation.CLRegion?) -> Void, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
