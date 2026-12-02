// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import RealityKit

extension КаталогAPI {
    mutating func б4d20a4edd1368b543d2f320f() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityKit.AccessibilityComponent.RotorType.!=(AccessibilityComponent.RotorType,AccessibilityComponent.RotorType)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (AccessibilityComponent.RotorType, AccessibilityComponent.RotorType) -> Bool", { $0 != $1 } as @MainActor @Sendable (AccessibilityComponent.RotorType, AccessibilityComponent.RotorType) -> Bool, главныйАктор: true)
        добавить("RealityKit.AccessibilityComponent.RotorType.==(AccessibilityComponent.RotorType,AccessibilityComponent.RotorType)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (AccessibilityComponent.RotorType, AccessibilityComponent.RotorType) -> Bool", { $0 == $1 } as @MainActor @Sendable (AccessibilityComponent.RotorType, AccessibilityComponent.RotorType) -> Bool, главныйАктор: true)
        добавить("RealityKit.AccessibilityComponent.RotorType.custom(Foundation.LocalizedStringResource)", "AccessibilityComponent.RotorType", "{ AccessibilityComponent.RotorType.custom($0) } as @MainActor @Sendable (Foundation.LocalizedStringResource) -> AccessibilityComponent.RotorType", { AccessibilityComponent.RotorType.custom($0) } as @MainActor @Sendable (Foundation.LocalizedStringResource) -> AccessibilityComponent.RotorType, главныйАктор: true)
        добавить("RealityKit.AccessibilityComponent.customRotors(RealityKit.AccessibilityComponent)", "[AccessibilityComponent.RotorType]", "{ $0.customRotors } as @MainActor @Sendable (RealityKit.AccessibilityComponent) -> [AccessibilityComponent.RotorType]", { $0.customRotors } as @MainActor @Sendable (RealityKit.AccessibilityComponent) -> [AccessibilityComponent.RotorType], главныйАктор: true)
        добавитьИзменение("RealityKit.AccessibilityComponent.customRotors(RealityKit.AccessibilityComponent,[AccessibilityComponent.RotorType]) set", "Void", "{ $0.customRotors = $1 } as @MainActor @Sendable (inout RealityKit.AccessibilityComponent, [AccessibilityComponent.RotorType]) -> Void", { $0.customRotors = $1 } as @MainActor @Sendable (inout RealityKit.AccessibilityComponent, [AccessibilityComponent.RotorType]) -> Void, главныйАктор: true)
        добавить("RealityKit.Entity.accessibilityCustomRotors(RealityKit.Entity)", "[AccessibilityComponent.RotorType]", "{ $0.accessibilityCustomRotors } as @MainActor @Sendable (RealityKit.Entity) -> [AccessibilityComponent.RotorType]", { $0.accessibilityCustomRotors } as @MainActor @Sendable (RealityKit.Entity) -> [AccessibilityComponent.RotorType], главныйАктор: true)
        добавитьИзменение("RealityKit.Entity.accessibilityCustomRotors(RealityKit.Entity,[AccessibilityComponent.RotorType]) set", "Void", "{ $0.accessibilityCustomRotors = $1 } as @MainActor @Sendable (inout RealityKit.Entity, [AccessibilityComponent.RotorType]) -> Void", { $0.accessibilityCustomRotors = $1 } as @MainActor @Sendable (inout RealityKit.Entity, [AccessibilityComponent.RotorType]) -> Void, главныйАктор: true)
    }
}
