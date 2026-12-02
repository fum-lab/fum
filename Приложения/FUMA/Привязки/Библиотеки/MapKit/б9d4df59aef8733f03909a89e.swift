// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MapKit
import SwiftUI

extension КаталогAPI {
    mutating func б9d4df59aef8733f03909a89e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MapKit.MapFeature.!=(MapFeature,MapFeature)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (MapFeature, MapFeature) -> Bool", { $0 != $1 } as @MainActor @Sendable (MapFeature, MapFeature) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("MapKit.MapFeature.==(MapFeature,MapFeature)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (MapFeature, MapFeature) -> Bool", { $0 == $1 } as @MainActor @Sendable (MapFeature, MapFeature) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("MapKit.MapFeature.hashValue(MapFeature)", "Int", "{ $0.hashValue } as @MainActor @Sendable (MapFeature) -> Int", { $0.hashValue } as @MainActor @Sendable (MapFeature) -> Int, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
