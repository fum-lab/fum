// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuartzCore

extension КаталогAPI {
    mutating func б9658c57737ec1102c559f044() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuartzCore.CALayer.wantsDynamicContentScaling(CALayer)", "Bool", "{ $0.wantsDynamicContentScaling } as @MainActor @Sendable (CALayer) -> Bool", { $0.wantsDynamicContentScaling } as @MainActor @Sendable (CALayer) -> Bool, главныйАктор: true)
        добавитьИзменение("QuartzCore.CALayer.wantsDynamicContentScaling(CALayer,Bool) set", "Void", "{ $0.wantsDynamicContentScaling = $1 } as @MainActor @Sendable (inout CALayer, Bool) -> Void", { $0.wantsDynamicContentScaling = $1 } as @MainActor @Sendable (inout CALayer, Bool) -> Void, главныйАктор: true)
    }
}
