// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import EventKit
import Foundation
import MapKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4fbd1a2865df27c733d084e6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("EventKit.EKStructuredLocation.init(mapItem:MapKit.MKMapItem)", "EKStructuredLocation", "{ EKStructuredLocation(mapItem: $0) } as @MainActor @Sendable (MapKit.MKMapItem) -> EKStructuredLocation", { EKStructuredLocation(mapItem: $0) } as @MainActor @Sendable (MapKit.MKMapItem) -> EKStructuredLocation, зависимости: ["MapKit"], главныйАктор: true)
    }
}
#endif
