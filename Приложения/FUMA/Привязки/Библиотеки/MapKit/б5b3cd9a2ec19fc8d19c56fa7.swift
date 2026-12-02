// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import GeoToolbox
import MapKit

extension КаталогAPI {
    mutating func б5b3cd9a2ec19fc8d19c56fa7() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.MKMapItemRequest.init(placeDescriptor:GeoToolbox.PlaceDescriptor)", "MKMapItemRequest", "{ MKMapItemRequest(placeDescriptor: $0) } as @MainActor @Sendable (GeoToolbox.PlaceDescriptor) -> MKMapItemRequest", { MKMapItemRequest(placeDescriptor: $0) } as @MainActor @Sendable (GeoToolbox.PlaceDescriptor) -> MKMapItemRequest, зависимости: ["GeoToolbox"], главныйАктор: true)
        добавить("MapKit.MKMapItemRequest.placeDescriptor(MKMapItemRequest)", "GeoToolbox.PlaceDescriptor?", "{ $0.placeDescriptor } as @MainActor @Sendable (MKMapItemRequest) -> GeoToolbox.PlaceDescriptor?", { $0.placeDescriptor } as @MainActor @Sendable (MKMapItemRequest) -> GeoToolbox.PlaceDescriptor?, зависимости: ["GeoToolbox"], главныйАктор: true)
    }
}
