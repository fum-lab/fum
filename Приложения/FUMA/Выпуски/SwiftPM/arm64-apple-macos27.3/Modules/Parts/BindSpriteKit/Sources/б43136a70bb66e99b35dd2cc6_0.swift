// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import SpriteKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б43136a70bb66e99b35dd2cc6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SKAction.follow(CoreGraphics.CGPath,asOffset:Bool,orientToPath:Bool,speed:CGFloat)", "SKAction", "{ SKAction.follow($0, asOffset: $1, orientToPath: $2, speed: $3) } as @MainActor @Sendable (CoreGraphics.CGPath, Bool, Bool, CGFloat) -> SKAction", { SKAction.follow($0, asOffset: $1, orientToPath: $2, speed: $3) } as @MainActor @Sendable (CoreGraphics.CGPath, Bool, Bool, CGFloat) -> SKAction, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKAction.follow(CoreGraphics.CGPath,speed:CGFloat)", "SKAction", "{ SKAction.follow($0, speed: $1) } as @MainActor @Sendable (CoreGraphics.CGPath, CGFloat) -> SKAction", { SKAction.follow($0, speed: $1) } as @MainActor @Sendable (CoreGraphics.CGPath, CGFloat) -> SKAction, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKPhysicsBody.init(edgeChainFrom:CoreGraphics.CGPath)", "SKPhysicsBody", "{ SKPhysicsBody(edgeChainFrom: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKPhysicsBody", { SKPhysicsBody(edgeChainFrom: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKPhysicsBody, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKPhysicsBody.init(edgeLoopFrom:CoreGraphics.CGPath)", "SKPhysicsBody", "{ SKPhysicsBody(edgeLoopFrom: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKPhysicsBody", { SKPhysicsBody(edgeLoopFrom: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKPhysicsBody, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKPhysicsBody.init(polygonFrom:CoreGraphics.CGPath)", "SKPhysicsBody", "{ SKPhysicsBody(polygonFrom: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKPhysicsBody", { SKPhysicsBody(polygonFrom: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKPhysicsBody, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKRegion.init(path:CoreGraphics.CGPath)", "SKRegion", "{ SKRegion(path: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKRegion", { SKRegion(path: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKRegion, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKRegion.path(SKRegion)", "CoreGraphics.CGPath?", "{ $0.path } as @MainActor @Sendable (SKRegion) -> CoreGraphics.CGPath?", { $0.path } as @MainActor @Sendable (SKRegion) -> CoreGraphics.CGPath?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKShapeNode.init(path:CoreGraphics.CGPath)", "SKShapeNode", "{ SKShapeNode(path: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKShapeNode", { SKShapeNode(path: $0) } as @MainActor @Sendable (CoreGraphics.CGPath) -> SKShapeNode, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKShapeNode.init(path:CoreGraphics.CGPath,centered:Bool)", "SKShapeNode", "{ SKShapeNode(path: $0, centered: $1) } as @MainActor @Sendable (CoreGraphics.CGPath, Bool) -> SKShapeNode", { SKShapeNode(path: $0, centered: $1) } as @MainActor @Sendable (CoreGraphics.CGPath, Bool) -> SKShapeNode, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKShapeNode.path(SKShapeNode)", "CoreGraphics.CGPath?", "{ $0.path } as @MainActor @Sendable (SKShapeNode) -> CoreGraphics.CGPath?", { $0.path } as @MainActor @Sendable (SKShapeNode) -> CoreGraphics.CGPath?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKShapeNode.path(SKShapeNode,CoreGraphics.CGPath?) set", "Void", "{ $0.path = $1 } as @MainActor @Sendable (inout SKShapeNode, CoreGraphics.CGPath?) -> Void", { $0.path = $1 } as @MainActor @Sendable (inout SKShapeNode, CoreGraphics.CGPath?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKTexture.cgImage(SKTexture)", "CoreGraphics.CGImage", "{ $0.cgImage() } as @MainActor @Sendable (SKTexture) -> CoreGraphics.CGImage", { $0.cgImage() } as @MainActor @Sendable (SKTexture) -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("SpriteKit.SKTexture.init(cgImage:CoreGraphics.CGImage)", "SKTexture", "{ SKTexture(cgImage: $0) } as @MainActor @Sendable (CoreGraphics.CGImage) -> SKTexture", { SKTexture(cgImage: $0) } as @MainActor @Sendable (CoreGraphics.CGImage) -> SKTexture, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
