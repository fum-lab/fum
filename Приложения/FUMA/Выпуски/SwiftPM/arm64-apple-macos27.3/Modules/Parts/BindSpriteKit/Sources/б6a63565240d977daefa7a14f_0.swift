// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SceneKit
import SpriteKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6a63565240d977daefa7a14f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SK3DNode.pointOfView(SK3DNode)", "SceneKit.SCNNode?", "{ $0.pointOfView } as @MainActor @Sendable (SK3DNode) -> SceneKit.SCNNode?", { $0.pointOfView } as @MainActor @Sendable (SK3DNode) -> SceneKit.SCNNode?, зависимости: ["SceneKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SK3DNode.pointOfView(SK3DNode,SceneKit.SCNNode?) set", "Void", "{ $0.pointOfView = $1 } as @MainActor @Sendable (inout SK3DNode, SceneKit.SCNNode?) -> Void", { $0.pointOfView = $1 } as @MainActor @Sendable (inout SK3DNode, SceneKit.SCNNode?) -> Void, зависимости: ["SceneKit"], главныйАктор: true)
        добавить("SpriteKit.SK3DNode.scnScene(SK3DNode)", "SceneKit.SCNScene?", "{ $0.scnScene } as @MainActor @Sendable (SK3DNode) -> SceneKit.SCNScene?", { $0.scnScene } as @MainActor @Sendable (SK3DNode) -> SceneKit.SCNScene?, зависимости: ["SceneKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SK3DNode.scnScene(SK3DNode,SceneKit.SCNScene?) set", "Void", "{ $0.scnScene = $1 } as @MainActor @Sendable (inout SK3DNode, SceneKit.SCNScene?) -> Void", { $0.scnScene = $1 } as @MainActor @Sendable (inout SK3DNode, SceneKit.SCNScene?) -> Void, зависимости: ["SceneKit"], главныйАктор: true)
    }
}
#endif
