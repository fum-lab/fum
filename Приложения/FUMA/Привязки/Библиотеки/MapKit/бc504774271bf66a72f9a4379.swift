// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import MapKit
import SwiftUI

extension КаталогAPI {
    mutating func бc504774271bf66a72f9a4379() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.UserLocation.heading(UserLocation)", "CoreLocation.CLHeading?", "{ $0.heading } as @MainActor @Sendable (UserLocation) -> CoreLocation.CLHeading?", { $0.heading } as @MainActor @Sendable (UserLocation) -> CoreLocation.CLHeading?, зависимости: ["CoreLocation", "SwiftUI"], главныйАктор: true)
    }
}
