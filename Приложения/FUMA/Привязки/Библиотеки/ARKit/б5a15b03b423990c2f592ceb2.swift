// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKit
import Foundation
import SpriteKit

extension КаталогAPI {
    mutating func б5a15b03b423990c2f592ceb2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKit.ARSKView.anchor(ARSKView,SpriteKit.SKNode)", "ARAnchor?", "{ $0.anchor(for: $1) } as @MainActor @Sendable (ARSKView, SpriteKit.SKNode) -> ARAnchor?", { $0.anchor(for: $1) } as @MainActor @Sendable (ARSKView, SpriteKit.SKNode) -> ARAnchor?, зависимости: ["SpriteKit"], главныйАктор: true)
        добавить("ARKit.ARSKView.node(ARSKView,ARAnchor)", "SpriteKit.SKNode?", "{ $0.node(for: $1) } as @MainActor @Sendable (ARSKView, ARAnchor) -> SpriteKit.SKNode?", { $0.node(for: $1) } as @MainActor @Sendable (ARSKView, ARAnchor) -> SpriteKit.SKNode?, зависимости: ["SpriteKit"], главныйАктор: true)
    }
}
