// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKitCore
import Foundation
import QuartzCore

extension КаталогAPI {
    mutating func модуль3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKitCore.ARSession.viewLayer(ARSession)", "QuartzCore.CALayer?", "{ $0.viewLayer } as @MainActor @Sendable (ARSession) -> QuartzCore.CALayer?", { $0.viewLayer } as @MainActor @Sendable (ARSession) -> QuartzCore.CALayer?, зависимости: ["QuartzCore"], главныйАктор: true)
        добавитьИзменение("ARKitCore.ARSession.viewLayer(ARSession,QuartzCore.CALayer?) set", "Void", "{ $0.viewLayer = $1 } as @MainActor @Sendable (inout ARSession, QuartzCore.CALayer?) -> Void", { $0.viewLayer = $1 } as @MainActor @Sendable (inout ARSession, QuartzCore.CALayer?) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
    }
}
