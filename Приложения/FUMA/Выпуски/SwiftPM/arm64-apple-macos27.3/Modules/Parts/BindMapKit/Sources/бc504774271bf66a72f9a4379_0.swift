// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import MapKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc504774271bf66a72f9a4379_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.UserLocation.heading(UserLocation)", "CoreLocation.CLHeading?", "{ $0.heading } as @MainActor @Sendable (UserLocation) -> CoreLocation.CLHeading?", { $0.heading } as @MainActor @Sendable (UserLocation) -> CoreLocation.CLHeading?, зависимости: ["CoreLocation", "SwiftUI"], главныйАктор: true)
    }
}
#endif
