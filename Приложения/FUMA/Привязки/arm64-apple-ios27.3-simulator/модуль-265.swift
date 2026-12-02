// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameplayKit
import SceneKit

extension КаталогAPI {
    mutating func модуль265() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameplayKit.GKSCNNodeComponent.init(node:SceneKit.SCNNode)", "GKSCNNodeComponent", "{ GKSCNNodeComponent(node: $0) } as @MainActor @Sendable (SceneKit.SCNNode) -> GKSCNNodeComponent", { GKSCNNodeComponent(node: $0) } as @MainActor @Sendable (SceneKit.SCNNode) -> GKSCNNodeComponent, зависимости: ["SceneKit"], главныйАктор: true)
        добавить("GameplayKit.GKSCNNodeComponent.node(GKSCNNodeComponent)", "SceneKit.SCNNode", "{ $0.node } as @MainActor @Sendable (GKSCNNodeComponent) -> SceneKit.SCNNode", { $0.node } as @MainActor @Sendable (GKSCNNodeComponent) -> SceneKit.SCNNode, зависимости: ["SceneKit"], главныйАктор: true)
    }
}
