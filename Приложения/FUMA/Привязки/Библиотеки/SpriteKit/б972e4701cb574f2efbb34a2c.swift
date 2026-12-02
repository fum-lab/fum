// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import SpriteKit

extension КаталогAPI {
    mutating func б972e4701cb574f2efbb34a2c() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SKEffectNode.filter(SKEffectNode)", "CoreImage.CIFilter?", "{ $0.filter } as @MainActor @Sendable (SKEffectNode) -> CoreImage.CIFilter?", { $0.filter } as @MainActor @Sendable (SKEffectNode) -> CoreImage.CIFilter?, зависимости: ["CoreImage"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKEffectNode.filter(SKEffectNode,CoreImage.CIFilter?) set", "Void", "{ $0.filter = $1 } as @MainActor @Sendable (inout SKEffectNode, CoreImage.CIFilter?) -> Void", { $0.filter = $1 } as @MainActor @Sendable (inout SKEffectNode, CoreImage.CIFilter?) -> Void, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("SpriteKit.SKTexture.applying(SKTexture,CoreImage.CIFilter)", "SKTexture", "{ $0.applying($1) } as @MainActor @Sendable (SKTexture, CoreImage.CIFilter) -> SKTexture", { $0.applying($1) } as @MainActor @Sendable (SKTexture, CoreImage.CIFilter) -> SKTexture, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
