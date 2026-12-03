// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import SpriteKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf3f759f02f0a3f221b583ced_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SKEmitterNode.particleColor(SKEmitterNode)", "AppKit.NSColor", "{ $0.particleColor } as @MainActor @Sendable (SKEmitterNode) -> AppKit.NSColor", { $0.particleColor } as @MainActor @Sendable (SKEmitterNode) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKEmitterNode.particleColor(SKEmitterNode,AppKit.NSColor) set", "Void", "{ $0.particleColor = $1 } as @MainActor @Sendable (inout SKEmitterNode, AppKit.NSColor) -> Void", { $0.particleColor = $1 } as @MainActor @Sendable (inout SKEmitterNode, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKLabelNode.color(SKLabelNode)", "AppKit.NSColor?", "{ $0.color } as @MainActor @Sendable (SKLabelNode) -> AppKit.NSColor?", { $0.color } as @MainActor @Sendable (SKLabelNode) -> AppKit.NSColor?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKLabelNode.color(SKLabelNode,AppKit.NSColor?) set", "Void", "{ $0.color = $1 } as @MainActor @Sendable (inout SKLabelNode, AppKit.NSColor?) -> Void", { $0.color = $1 } as @MainActor @Sendable (inout SKLabelNode, AppKit.NSColor?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKLabelNode.fontColor(SKLabelNode)", "AppKit.NSColor?", "{ $0.fontColor } as @MainActor @Sendable (SKLabelNode) -> AppKit.NSColor?", { $0.fontColor } as @MainActor @Sendable (SKLabelNode) -> AppKit.NSColor?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKLabelNode.fontColor(SKLabelNode,AppKit.NSColor?) set", "Void", "{ $0.fontColor = $1 } as @MainActor @Sendable (inout SKLabelNode, AppKit.NSColor?) -> Void", { $0.fontColor = $1 } as @MainActor @Sendable (inout SKLabelNode, AppKit.NSColor?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKLightNode.ambientColor(SKLightNode)", "AppKit.NSColor", "{ $0.ambientColor } as @MainActor @Sendable (SKLightNode) -> AppKit.NSColor", { $0.ambientColor } as @MainActor @Sendable (SKLightNode) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKLightNode.ambientColor(SKLightNode,AppKit.NSColor) set", "Void", "{ $0.ambientColor = $1 } as @MainActor @Sendable (inout SKLightNode, AppKit.NSColor) -> Void", { $0.ambientColor = $1 } as @MainActor @Sendable (inout SKLightNode, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKLightNode.lightColor(SKLightNode)", "AppKit.NSColor", "{ $0.lightColor } as @MainActor @Sendable (SKLightNode) -> AppKit.NSColor", { $0.lightColor } as @MainActor @Sendable (SKLightNode) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKLightNode.lightColor(SKLightNode,AppKit.NSColor) set", "Void", "{ $0.lightColor = $1 } as @MainActor @Sendable (inout SKLightNode, AppKit.NSColor) -> Void", { $0.lightColor = $1 } as @MainActor @Sendable (inout SKLightNode, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKLightNode.shadowColor(SKLightNode)", "AppKit.NSColor", "{ $0.shadowColor } as @MainActor @Sendable (SKLightNode) -> AppKit.NSColor", { $0.shadowColor } as @MainActor @Sendable (SKLightNode) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKLightNode.shadowColor(SKLightNode,AppKit.NSColor) set", "Void", "{ $0.shadowColor = $1 } as @MainActor @Sendable (inout SKLightNode, AppKit.NSColor) -> Void", { $0.shadowColor = $1 } as @MainActor @Sendable (inout SKLightNode, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKScene.backgroundColor(SKScene)", "AppKit.NSColor", "{ $0.backgroundColor } as @MainActor @Sendable (SKScene) -> AppKit.NSColor", { $0.backgroundColor } as @MainActor @Sendable (SKScene) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKScene.backgroundColor(SKScene,AppKit.NSColor) set", "Void", "{ $0.backgroundColor = $1 } as @MainActor @Sendable (inout SKScene, AppKit.NSColor) -> Void", { $0.backgroundColor = $1 } as @MainActor @Sendable (inout SKScene, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKShapeNode.fillColor(SKShapeNode)", "AppKit.NSColor", "{ $0.fillColor } as @MainActor @Sendable (SKShapeNode) -> AppKit.NSColor", { $0.fillColor } as @MainActor @Sendable (SKShapeNode) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKShapeNode.fillColor(SKShapeNode,AppKit.NSColor) set", "Void", "{ $0.fillColor = $1 } as @MainActor @Sendable (inout SKShapeNode, AppKit.NSColor) -> Void", { $0.fillColor = $1 } as @MainActor @Sendable (inout SKShapeNode, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKShapeNode.strokeColor(SKShapeNode)", "AppKit.NSColor", "{ $0.strokeColor } as @MainActor @Sendable (SKShapeNode) -> AppKit.NSColor", { $0.strokeColor } as @MainActor @Sendable (SKShapeNode) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKShapeNode.strokeColor(SKShapeNode,AppKit.NSColor) set", "Void", "{ $0.strokeColor = $1 } as @MainActor @Sendable (inout SKShapeNode, AppKit.NSColor) -> Void", { $0.strokeColor = $1 } as @MainActor @Sendable (inout SKShapeNode, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKSpriteNode.color(SKSpriteNode)", "AppKit.NSColor", "{ $0.color } as @MainActor @Sendable (SKSpriteNode) -> AppKit.NSColor", { $0.color } as @MainActor @Sendable (SKSpriteNode) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKSpriteNode.color(SKSpriteNode,AppKit.NSColor) set", "Void", "{ $0.color = $1 } as @MainActor @Sendable (inout SKSpriteNode, AppKit.NSColor) -> Void", { $0.color = $1 } as @MainActor @Sendable (inout SKSpriteNode, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKSpriteNode.init(color:AppKit.NSColor,size:CGSize)", "SKSpriteNode", "{ SKSpriteNode(color: $0, size: $1) } as @MainActor @Sendable (AppKit.NSColor, CGSize) -> SKSpriteNode", { SKSpriteNode(color: $0, size: $1) } as @MainActor @Sendable (AppKit.NSColor, CGSize) -> SKSpriteNode, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKSpriteNode.init(texture:SKTexture?,color:AppKit.NSColor,size:CGSize)", "SKSpriteNode", "{ SKSpriteNode(texture: $0, color: $1, size: $2) } as @MainActor @Sendable (SKTexture?, AppKit.NSColor, CGSize) -> SKSpriteNode", { SKSpriteNode(texture: $0, color: $1, size: $2) } as @MainActor @Sendable (SKTexture?, AppKit.NSColor, CGSize) -> SKSpriteNode, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKTexture.init(image:AppKit.NSImage)", "SKTexture", "{ SKTexture(image: $0) } as @MainActor @Sendable (AppKit.NSImage) -> SKTexture", { SKTexture(image: $0) } as @MainActor @Sendable (AppKit.NSImage) -> SKTexture, зависимости: ["AppKit"], главныйАктор: true)
        добавить("SpriteKit.SKTileMapNode.color(SKTileMapNode)", "AppKit.NSColor", "{ $0.color } as @MainActor @Sendable (SKTileMapNode) -> AppKit.NSColor", { $0.color } as @MainActor @Sendable (SKTileMapNode) -> AppKit.NSColor, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKTileMapNode.color(SKTileMapNode,AppKit.NSColor) set", "Void", "{ $0.color = $1 } as @MainActor @Sendable (inout SKTileMapNode, AppKit.NSColor) -> Void", { $0.color = $1 } as @MainActor @Sendable (inout SKTileMapNode, AppKit.NSColor) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
