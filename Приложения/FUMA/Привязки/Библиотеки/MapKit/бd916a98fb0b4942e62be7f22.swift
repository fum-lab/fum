// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import MapKit

extension КаталогAPI {
    mutating func бd916a98fb0b4942e62be7f22() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.MKUserLocation.heading(MKUserLocation)", "CoreLocation.CLHeading?", "{ $0.heading } as @MainActor @Sendable (MKUserLocation) -> CoreLocation.CLHeading?", { $0.heading } as @MainActor @Sendable (MKUserLocation) -> CoreLocation.CLHeading?, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
