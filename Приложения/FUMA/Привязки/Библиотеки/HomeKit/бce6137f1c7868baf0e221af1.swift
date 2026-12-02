// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import HomeKit

extension КаталогAPI {
    mutating func бce6137f1c7868baf0e221af1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("HomeKit.HMLocationEvent.init(region:CoreLocation.CLRegion)", "HMLocationEvent", "{ HMLocationEvent(region: $0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> HMLocationEvent", { HMLocationEvent(region: $0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> HMLocationEvent, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
