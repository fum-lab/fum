// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ARKit
import Foundation
import SceneKit

extension КаталогAPI {
    mutating func б8b4d2dadb393abef6af4f0d3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ARKit.ARSCNView.anchor(ARSCNView,SceneKit.SCNNode)", "ARAnchor?", "{ $0.anchor(for: $1) } as @MainActor @Sendable (ARSCNView, SceneKit.SCNNode) -> ARAnchor?", { $0.anchor(for: $1) } as @MainActor @Sendable (ARSCNView, SceneKit.SCNNode) -> ARAnchor?, зависимости: ["SceneKit"], главныйАктор: true)
        добавить("ARKit.ARSCNView.node(ARSCNView,ARAnchor)", "SceneKit.SCNNode?", "{ $0.node(for: $1) } as @MainActor @Sendable (ARSCNView, ARAnchor) -> SceneKit.SCNNode?", { $0.node(for: $1) } as @MainActor @Sendable (ARSCNView, ARAnchor) -> SceneKit.SCNNode?, зависимости: ["SceneKit"], главныйАктор: true)
        добавить("ARKit.ARSCNView.scene(ARSCNView)", "SceneKit.SCNScene", "{ $0.scene } as @MainActor @Sendable (ARSCNView) -> SceneKit.SCNScene", { $0.scene } as @MainActor @Sendable (ARSCNView) -> SceneKit.SCNScene, зависимости: ["SceneKit"], главныйАктор: true)
        добавитьИзменение("ARKit.ARSCNView.scene(ARSCNView,SceneKit.SCNScene) set", "Void", "{ $0.scene = $1 } as @MainActor @Sendable (inout ARSCNView, SceneKit.SCNScene) -> Void", { $0.scene = $1 } as @MainActor @Sendable (inout ARSCNView, SceneKit.SCNScene) -> Void, зависимости: ["SceneKit"], главныйАктор: true)
    }
}
