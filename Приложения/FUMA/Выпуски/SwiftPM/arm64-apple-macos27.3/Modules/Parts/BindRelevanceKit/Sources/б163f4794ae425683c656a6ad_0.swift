// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import RelevanceKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б163f4794ae425683c656a6ad_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RelevanceKit.RelevantContext.location(CoreLocation.CLRegion)", "RelevantContext", "{ RelevantContext.location($0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> RelevantContext", { RelevantContext.location($0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> RelevantContext, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
#endif
