// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppIntents
import CoreLocation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б18e4e680bfa414c34ca1099d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppIntents.CLPlacemark.localizedStringResource(CoreLocation.CLPlacemark)", "Foundation.LocalizedStringResource", "{ $0.localizedStringResource } as @Sendable (CoreLocation.CLPlacemark) -> Foundation.LocalizedStringResource", { $0.localizedStringResource } as @Sendable (CoreLocation.CLPlacemark) -> Foundation.LocalizedStringResource, зависимости: ["CoreLocation"])
    }
}
#endif
