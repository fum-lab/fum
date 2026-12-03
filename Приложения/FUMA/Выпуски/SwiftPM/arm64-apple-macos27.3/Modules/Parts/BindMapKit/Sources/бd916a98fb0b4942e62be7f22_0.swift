// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import MapKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd916a98fb0b4942e62be7f22_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.MKUserLocation.heading(MKUserLocation)", "CoreLocation.CLHeading?", "{ $0.heading } as @MainActor @Sendable (MKUserLocation) -> CoreLocation.CLHeading?", { $0.heading } as @MainActor @Sendable (MKUserLocation) -> CoreLocation.CLHeading?, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
#endif
