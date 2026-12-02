// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import HomeKit

extension КаталогAPI {
    mutating func бf8332efb14ab2c37bede79d0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("HomeKit.HMLocationEvent.region(HMLocationEvent)", "CoreLocation.CLRegion?", "{ $0.region } as @MainActor @Sendable (HMLocationEvent) -> CoreLocation.CLRegion?", { $0.region } as @MainActor @Sendable (HMLocationEvent) -> CoreLocation.CLRegion?, зависимости: ["CoreLocation"], главныйАктор: true)
        добавить("HomeKit.HMMutableLocationEvent.region(HMMutableLocationEvent)", "CoreLocation.CLRegion?", "{ $0.region } as @MainActor @Sendable (HMMutableLocationEvent) -> CoreLocation.CLRegion?", { $0.region } as @MainActor @Sendable (HMMutableLocationEvent) -> CoreLocation.CLRegion?, зависимости: ["CoreLocation"], главныйАктор: true)
        добавитьИзменение("HomeKit.HMMutableLocationEvent.region(HMMutableLocationEvent,CoreLocation.CLRegion?) set", "Void", "{ $0.region = $1 } as @MainActor @Sendable (inout HMMutableLocationEvent, CoreLocation.CLRegion?) -> Void", { $0.region = $1 } as @MainActor @Sendable (inout HMMutableLocationEvent, CoreLocation.CLRegion?) -> Void, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
