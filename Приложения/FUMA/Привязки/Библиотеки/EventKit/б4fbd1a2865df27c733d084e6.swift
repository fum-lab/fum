// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import EventKit
import Foundation
import MapKit

extension КаталогAPI {
    mutating func б4fbd1a2865df27c733d084e6() {
        часть0()
    }

    private mutating func часть0() {
        добавить("EventKit.EKStructuredLocation.init(mapItem:MapKit.MKMapItem)", "EKStructuredLocation", "{ EKStructuredLocation(mapItem: $0) } as @MainActor @Sendable (MapKit.MKMapItem) -> EKStructuredLocation", { EKStructuredLocation(mapItem: $0) } as @MainActor @Sendable (MapKit.MKMapItem) -> EKStructuredLocation, зависимости: ["MapKit"], главныйАктор: true)
    }
}
