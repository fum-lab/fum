// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SpriteKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSpriteKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SpriteKit.SKActionTimingMode.rawValue(SKActionTimingMode)", "Int", "{ $0.rawValue } as @Sendable (SKActionTimingMode) -> Int", { $0.rawValue } as @Sendable (SKActionTimingMode) -> Int)
        добавить("SpriteKit.SKAttributeType.rawValue(SKAttributeType)", "Int", "{ $0.rawValue } as @Sendable (SKAttributeType) -> Int", { $0.rawValue } as @Sendable (SKAttributeType) -> Int)
        добавить("SpriteKit.SKBlendMode.rawValue(SKBlendMode)", "Int", "{ $0.rawValue } as @Sendable (SKBlendMode) -> Int", { $0.rawValue } as @Sendable (SKBlendMode) -> Int)
        добавить("SpriteKit.SKInterpolationMode.rawValue(SKInterpolationMode)", "Int", "{ $0.rawValue } as @Sendable (SKInterpolationMode) -> Int", { $0.rawValue } as @Sendable (SKInterpolationMode) -> Int)
        добавить("SpriteKit.SKLabelHorizontalAlignmentMode.rawValue(SKLabelHorizontalAlignmentMode)", "Int", "{ $0.rawValue } as @Sendable (SKLabelHorizontalAlignmentMode) -> Int", { $0.rawValue } as @Sendable (SKLabelHorizontalAlignmentMode) -> Int)
        добавить("SpriteKit.SKLabelVerticalAlignmentMode.rawValue(SKLabelVerticalAlignmentMode)", "Int", "{ $0.rawValue } as @Sendable (SKLabelVerticalAlignmentMode) -> Int", { $0.rawValue } as @Sendable (SKLabelVerticalAlignmentMode) -> Int)
        добавить("SpriteKit.SKParticleRenderOrder.rawValue(SKParticleRenderOrder)", "UInt", "{ $0.rawValue } as @Sendable (SKParticleRenderOrder) -> UInt", { $0.rawValue } as @Sendable (SKParticleRenderOrder) -> UInt)
        добавить("SpriteKit.SKRepeatMode.rawValue(SKRepeatMode)", "Int", "{ $0.rawValue } as @Sendable (SKRepeatMode) -> Int", { $0.rawValue } as @Sendable (SKRepeatMode) -> Int)
        добавить("SpriteKit.SKSceneScaleMode.rawValue(SKSceneScaleMode)", "Int", "{ $0.rawValue } as @Sendable (SKSceneScaleMode) -> Int", { $0.rawValue } as @Sendable (SKSceneScaleMode) -> Int)
        добавить("SpriteKit.SKTextureFilteringMode.rawValue(SKTextureFilteringMode)", "Int", "{ $0.rawValue } as @Sendable (SKTextureFilteringMode) -> Int", { $0.rawValue } as @Sendable (SKTextureFilteringMode) -> Int)
        добавить("SpriteKit.SKTileAdjacencyMask.rawValue(SKTileAdjacencyMask)", "UInt", "{ $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt", { $0.rawValue } as @Sendable (SKTileAdjacencyMask) -> UInt)
        добавить("SpriteKit.SKTileDefinitionRotation.rawValue(SKTileDefinitionRotation)", "UInt", "{ $0.rawValue } as @Sendable (SKTileDefinitionRotation) -> UInt", { $0.rawValue } as @Sendable (SKTileDefinitionRotation) -> UInt)
        добавить("SpriteKit.SKTileSetType.rawValue(SKTileSetType)", "UInt", "{ $0.rawValue } as @Sendable (SKTileSetType) -> UInt", { $0.rawValue } as @Sendable (SKTileSetType) -> UInt)
        добавить("SpriteKit.SKTransitionDirection.rawValue(SKTransitionDirection)", "Int", "{ $0.rawValue } as @Sendable (SKTransitionDirection) -> Int", { $0.rawValue } as @Sendable (SKTransitionDirection) -> Int)
        добавить("SpriteKit.SKUniformType.rawValue(SKUniformType)", "Int", "{ $0.rawValue } as @Sendable (SKUniformType) -> Int", { $0.rawValue } as @Sendable (SKUniformType) -> Int)
    }
}
#endif
