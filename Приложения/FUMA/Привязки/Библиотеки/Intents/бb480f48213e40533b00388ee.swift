// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import Intents

extension КаталогAPI {
    mutating func бb480f48213e40533b00388ee() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Intents.INLocationRelevanceProvider.init(region:CoreLocation.CLRegion)", "INLocationRelevanceProvider", "{ INLocationRelevanceProvider(region: $0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> INLocationRelevanceProvider", { INLocationRelevanceProvider(region: $0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> INLocationRelevanceProvider, зависимости: ["CoreLocation"], главныйАктор: true)
        добавить("Intents.INLocationRelevanceProvider.region(INLocationRelevanceProvider)", "CoreLocation.CLRegion", "{ $0.region } as @MainActor @Sendable (INLocationRelevanceProvider) -> CoreLocation.CLRegion", { $0.region } as @MainActor @Sendable (INLocationRelevanceProvider) -> CoreLocation.CLRegion, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
