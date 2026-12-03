// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameplayKit
import SpriteKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7cf4ecdf8e0f11cff48c8376_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameplayKit.GKSKNodeComponent.init(node:SpriteKit.SKNode)", "GKSKNodeComponent", "{ GKSKNodeComponent(node: $0) } as @MainActor @Sendable (SpriteKit.SKNode) -> GKSKNodeComponent", { GKSKNodeComponent(node: $0) } as @MainActor @Sendable (SpriteKit.SKNode) -> GKSKNodeComponent, зависимости: ["SpriteKit"], главныйАктор: true)
        добавить("GameplayKit.GKSKNodeComponent.node(GKSKNodeComponent)", "SpriteKit.SKNode", "{ $0.node } as @MainActor @Sendable (GKSKNodeComponent) -> SpriteKit.SKNode", { $0.node } as @MainActor @Sendable (GKSKNodeComponent) -> SpriteKit.SKNode, зависимости: ["SpriteKit"], главныйАктор: true)
        добавитьИзменение("GameplayKit.GKSKNodeComponent.node(GKSKNodeComponent,SpriteKit.SKNode) set", "Void", "{ $0.node = $1 } as @MainActor @Sendable (inout GKSKNodeComponent, SpriteKit.SKNode) -> Void", { $0.node = $1 } as @MainActor @Sendable (inout GKSKNodeComponent, SpriteKit.SKNode) -> Void, зависимости: ["SpriteKit"], главныйАктор: true)
    }
}
#endif
