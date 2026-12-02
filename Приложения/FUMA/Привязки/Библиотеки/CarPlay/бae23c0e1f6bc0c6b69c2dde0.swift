// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CarPlay
import Foundation
import MapKit

extension КаталогAPI {
    mutating func бae23c0e1f6bc0c6b69c2dde0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CarPlay.CPPointOfInterest.location(CPPointOfInterest)", "MapKit.MKMapItem", "{ $0.location } as @MainActor @Sendable (CPPointOfInterest) -> MapKit.MKMapItem", { $0.location } as @MainActor @Sendable (CPPointOfInterest) -> MapKit.MKMapItem, зависимости: ["MapKit"], главныйАктор: true)
        добавитьИзменение("CarPlay.CPPointOfInterest.location(CPPointOfInterest,MapKit.MKMapItem) set", "Void", "{ $0.location = $1 } as @MainActor @Sendable (inout CPPointOfInterest, MapKit.MKMapItem) -> Void", { $0.location = $1 } as @MainActor @Sendable (inout CPPointOfInterest, MapKit.MKMapItem) -> Void, зависимости: ["MapKit"], главныйАктор: true)
    }
}
