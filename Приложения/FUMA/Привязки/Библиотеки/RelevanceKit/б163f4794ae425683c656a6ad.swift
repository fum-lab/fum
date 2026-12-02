// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation
import RelevanceKit

extension КаталогAPI {
    mutating func б163f4794ae425683c656a6ad() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RelevanceKit.RelevantContext.location(CoreLocation.CLRegion)", "RelevantContext", "{ RelevantContext.location($0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> RelevantContext", { RelevantContext.location($0) } as @MainActor @Sendable (CoreLocation.CLRegion) -> RelevantContext, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
