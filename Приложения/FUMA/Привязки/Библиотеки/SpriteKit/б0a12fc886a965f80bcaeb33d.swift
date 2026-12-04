// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SpriteKit

extension КаталогAPI {
    mutating func б0a12fc886a965f80bcaeb33d() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SKAction.repeat(SKAction,count:Int)", "SKAction", "{ SKAction.repeat($0, count: $1) } as @MainActor @Sendable (SKAction, Int) -> SKAction", { SKAction.repeat($0, count: $1) } as @MainActor @Sendable (SKAction, Int) -> SKAction, главныйАктор: true)
        добавить("SpriteKit.SKNode.focusBehavior(SKNode)", "SKNodeFocusBehavior", "{ $0.focusBehavior } as @MainActor @Sendable (SKNode) -> SKNodeFocusBehavior", { $0.focusBehavior } as @MainActor @Sendable (SKNode) -> SKNodeFocusBehavior, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKNode.focusBehavior(SKNode,SKNodeFocusBehavior) set", "Void", "{ $0.focusBehavior = $1 } as @MainActor @Sendable (inout SKNode, SKNodeFocusBehavior) -> Void", { $0.focusBehavior = $1 } as @MainActor @Sendable (inout SKNode, SKNodeFocusBehavior) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKNode.isFocused(SKNode)", "Bool", "{ $0.isFocused } as @MainActor @Sendable (SKNode) -> Bool", { $0.isFocused } as @MainActor @Sendable (SKNode) -> Bool, главныйАктор: true)
        добавить("SpriteKit.SKNodeFocusBehavior.!=(SKNodeFocusBehavior,SKNodeFocusBehavior)", "Bool", "{ $0 != $1 } as @Sendable (SKNodeFocusBehavior, SKNodeFocusBehavior) -> Bool", { $0 != $1 } as @Sendable (SKNodeFocusBehavior, SKNodeFocusBehavior) -> Bool)
        добавить("SpriteKit.SKNodeFocusBehavior.focusable()", "SKNodeFocusBehavior", "{ SKNodeFocusBehavior.focusable } as @Sendable () -> SKNodeFocusBehavior", { SKNodeFocusBehavior.focusable } as @Sendable () -> SKNodeFocusBehavior)
        добавить("SpriteKit.SKNodeFocusBehavior.hashValue(SKNodeFocusBehavior)", "Int", "{ $0.hashValue } as @Sendable (SKNodeFocusBehavior) -> Int", { $0.hashValue } as @Sendable (SKNodeFocusBehavior) -> Int)
        добавить("SpriteKit.SKNodeFocusBehavior.init(rawValue:Int)", "SKNodeFocusBehavior?", "{ SKNodeFocusBehavior(rawValue: $0) } as @Sendable (Int) -> SKNodeFocusBehavior?", { SKNodeFocusBehavior(rawValue: $0) } as @Sendable (Int) -> SKNodeFocusBehavior?)
        добавить("SpriteKit.SKNodeFocusBehavior.none()", "SKNodeFocusBehavior", "{ SKNodeFocusBehavior.none } as @Sendable () -> SKNodeFocusBehavior", { SKNodeFocusBehavior.none } as @Sendable () -> SKNodeFocusBehavior)
        добавить("SpriteKit.SKNodeFocusBehavior.occluding()", "SKNodeFocusBehavior", "{ SKNodeFocusBehavior.occluding } as @Sendable () -> SKNodeFocusBehavior", { SKNodeFocusBehavior.occluding } as @Sendable () -> SKNodeFocusBehavior)
    }
}
