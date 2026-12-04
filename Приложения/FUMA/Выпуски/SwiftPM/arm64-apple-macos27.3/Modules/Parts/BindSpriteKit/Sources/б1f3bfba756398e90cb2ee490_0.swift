// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SpriteKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1f3bfba756398e90cb2ee490_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SKAction.repeat(SKAction,count:Int)", "SKAction", "{ SKAction.`repeat`($0, count: $1) } as @MainActor @Sendable (SKAction, Int) -> SKAction", { SKAction.`repeat`($0, count: $1) } as @MainActor @Sendable (SKAction, Int) -> SKAction, главныйАктор: true)
        добавить("SpriteKit.SKNode.accessibilityFrame(SKNode)", "CGRect", "{ $0.accessibilityFrame } as @MainActor @Sendable (SKNode) -> CGRect", { $0.accessibilityFrame } as @MainActor @Sendable (SKNode) -> CGRect, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKNode.accessibilityFrame(SKNode,CGRect) set", "Void", "{ $0.accessibilityFrame = $1 } as @MainActor @Sendable (inout SKNode, CGRect) -> Void", { $0.accessibilityFrame = $1 } as @MainActor @Sendable (inout SKNode, CGRect) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKNode.accessibilityHelp(SKNode)", "String?", "{ $0.accessibilityHelp } as @MainActor @Sendable (SKNode) -> String?", { $0.accessibilityHelp } as @MainActor @Sendable (SKNode) -> String?, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKNode.accessibilityHelp(SKNode,String?) set", "Void", "{ $0.accessibilityHelp = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void", { $0.accessibilityHelp = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKNode.accessibilityLabel(SKNode)", "String?", "{ $0.accessibilityLabel } as @MainActor @Sendable (SKNode) -> String?", { $0.accessibilityLabel } as @MainActor @Sendable (SKNode) -> String?, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKNode.accessibilityLabel(SKNode,String?) set", "Void", "{ $0.accessibilityLabel = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void", { $0.accessibilityLabel = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKNode.accessibilityRole(SKNode)", "String?", "{ $0.accessibilityRole } as @MainActor @Sendable (SKNode) -> String?", { $0.accessibilityRole } as @MainActor @Sendable (SKNode) -> String?, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKNode.accessibilityRole(SKNode,String?) set", "Void", "{ $0.accessibilityRole = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void", { $0.accessibilityRole = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKNode.accessibilityRoleDescription(SKNode)", "String?", "{ $0.accessibilityRoleDescription } as @MainActor @Sendable (SKNode) -> String?", { $0.accessibilityRoleDescription } as @MainActor @Sendable (SKNode) -> String?, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKNode.accessibilityRoleDescription(SKNode,String?) set", "Void", "{ $0.accessibilityRoleDescription = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void", { $0.accessibilityRoleDescription = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKNode.accessibilitySubrole(SKNode)", "String?", "{ $0.accessibilitySubrole } as @MainActor @Sendable (SKNode) -> String?", { $0.accessibilitySubrole } as @MainActor @Sendable (SKNode) -> String?, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKNode.accessibilitySubrole(SKNode,String?) set", "Void", "{ $0.accessibilitySubrole = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void", { $0.accessibilitySubrole = $1 } as @MainActor @Sendable (inout SKNode, String?) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKNode.isAccessibilityElement(SKNode)", "Bool", "{ $0.isAccessibilityElement } as @MainActor @Sendable (SKNode) -> Bool", { $0.isAccessibilityElement } as @MainActor @Sendable (SKNode) -> Bool, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKNode.isAccessibilityElement(SKNode,Bool) set", "Void", "{ $0.isAccessibilityElement = $1 } as @MainActor @Sendable (inout SKNode, Bool) -> Void", { $0.isAccessibilityElement = $1 } as @MainActor @Sendable (inout SKNode, Bool) -> Void, главныйАктор: true)
        добавить("SpriteKit.SKNode.isAccessibilityEnabled(SKNode)", "Bool", "{ $0.isAccessibilityEnabled } as @MainActor @Sendable (SKNode) -> Bool", { $0.isAccessibilityEnabled } as @MainActor @Sendable (SKNode) -> Bool, главныйАктор: true)
        добавитьИзменение("SpriteKit.SKNode.isAccessibilityEnabled(SKNode,Bool) set", "Void", "{ $0.isAccessibilityEnabled = $1 } as @MainActor @Sendable (inout SKNode, Bool) -> Void", { $0.isAccessibilityEnabled = $1 } as @MainActor @Sendable (inout SKNode, Bool) -> Void, главныйАктор: true)
    }
}
#endif
