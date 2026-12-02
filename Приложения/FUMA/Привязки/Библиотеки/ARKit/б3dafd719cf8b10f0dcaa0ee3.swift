// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKit
import Foundation
import QuartzCore

extension КаталогAPI {
    mutating func б3dafd719cf8b10f0dcaa0ee3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKit.ARSession.viewLayer(ARSession)", "QuartzCore.CALayer?", "{ $0.viewLayer } as @MainActor @Sendable (ARSession) -> QuartzCore.CALayer?", { $0.viewLayer } as @MainActor @Sendable (ARSession) -> QuartzCore.CALayer?, зависимости: ["QuartzCore"], главныйАктор: true)
        добавитьИзменение("ARKit.ARSession.viewLayer(ARSession,QuartzCore.CALayer?) set", "Void", "{ $0.viewLayer = $1 } as @MainActor @Sendable (inout ARSession, QuartzCore.CALayer?) -> Void", { $0.viewLayer = $1 } as @MainActor @Sendable (inout ARSession, QuartzCore.CALayer?) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
    }
}
