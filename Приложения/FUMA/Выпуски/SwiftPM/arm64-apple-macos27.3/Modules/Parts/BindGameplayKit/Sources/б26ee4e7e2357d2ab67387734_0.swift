// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameplayKit
import SceneKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б26ee4e7e2357d2ab67387734_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameplayKit.GKSCNNodeComponent.init(node:SceneKit.SCNNode)", "GKSCNNodeComponent", "{ GKSCNNodeComponent(node: $0) } as @MainActor @Sendable (SceneKit.SCNNode) -> GKSCNNodeComponent", { GKSCNNodeComponent(node: $0) } as @MainActor @Sendable (SceneKit.SCNNode) -> GKSCNNodeComponent, зависимости: ["SceneKit"], главныйАктор: true)
        добавить("GameplayKit.GKSCNNodeComponent.node(GKSCNNodeComponent)", "SceneKit.SCNNode", "{ $0.node } as @MainActor @Sendable (GKSCNNodeComponent) -> SceneKit.SCNNode", { $0.node } as @MainActor @Sendable (GKSCNNodeComponent) -> SceneKit.SCNNode, зависимости: ["SceneKit"], главныйАктор: true)
    }
}
#endif
