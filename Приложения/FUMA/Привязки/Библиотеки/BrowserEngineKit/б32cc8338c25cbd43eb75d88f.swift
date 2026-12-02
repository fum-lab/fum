// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import BrowserEngineKit
import Foundation
import QuartzCore

extension КаталогAPI {
    mutating func б32cc8338c25cbd43eb75d88f() {
        часть0()
    }

    private mutating func часть0() {
        добавить("BrowserEngineKit.LayerHierarchy.layer(LayerHierarchy)", "QuartzCore.CALayer?", "{ $0.layer } as @MainActor @Sendable (LayerHierarchy) -> QuartzCore.CALayer?", { $0.layer } as @MainActor @Sendable (LayerHierarchy) -> QuartzCore.CALayer?, зависимости: ["QuartzCore"], главныйАктор: true)
        добавитьИзменение("BrowserEngineKit.LayerHierarchy.layer(LayerHierarchy,QuartzCore.CALayer?) set", "Void", "{ $0.layer = $1 } as @MainActor @Sendable (inout LayerHierarchy, QuartzCore.CALayer?) -> Void", { $0.layer = $1 } as @MainActor @Sendable (inout LayerHierarchy, QuartzCore.CALayer?) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
    }
}
