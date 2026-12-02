// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SpriteKit

extension КаталогAPI {
    mutating func бedd4bf70bbbd9ae3f2eeb668() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SKEmitterNode.particleZPositionRange(SKEmitterNode)", "CGFloat", "{ $0.particleZPositionRange } as @MainActor @Sendable (SKEmitterNode) -> CGFloat", { $0.particleZPositionRange } as @MainActor @Sendable (SKEmitterNode) -> CGFloat, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKEmitterNode.particleZPositionRange(SKEmitterNode,CGFloat) set", "Void", "{ $0.particleZPositionRange = $1 } as @MainActor @Sendable (inout SKEmitterNode, CGFloat) -> Void", { $0.particleZPositionRange = $1 } as @MainActor @Sendable (inout SKEmitterNode, CGFloat) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKEmitterNode.particleZPositionSpeed(SKEmitterNode)", "CGFloat", "{ $0.particleZPositionSpeed } as @MainActor @Sendable (SKEmitterNode) -> CGFloat", { $0.particleZPositionSpeed } as @MainActor @Sendable (SKEmitterNode) -> CGFloat, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKEmitterNode.particleZPositionSpeed(SKEmitterNode,CGFloat) set", "Void", "{ $0.particleZPositionSpeed = $1 } as @MainActor @Sendable (inout SKEmitterNode, CGFloat) -> Void", { $0.particleZPositionSpeed = $1 } as @MainActor @Sendable (inout SKEmitterNode, CGFloat) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKVideoNode.init(videoFileNamed:String)", "SKVideoNode", "{ SKVideoNode(videoFileNamed: $0) } as @MainActor @Sendable (String) -> SKVideoNode", { SKVideoNode(videoFileNamed: $0) } as @MainActor @Sendable (String) -> SKVideoNode, главныйАктор: true)
        добавить("SpriteKit.SKVideoNode.init(videoURL:Foundation.URL)", "SKVideoNode", "{ SKVideoNode(videoURL: $0) } as @MainActor @Sendable (Foundation.URL) -> SKVideoNode", { SKVideoNode(videoURL: $0) } as @MainActor @Sendable (Foundation.URL) -> SKVideoNode, главныйАктор: true)
    }
}
