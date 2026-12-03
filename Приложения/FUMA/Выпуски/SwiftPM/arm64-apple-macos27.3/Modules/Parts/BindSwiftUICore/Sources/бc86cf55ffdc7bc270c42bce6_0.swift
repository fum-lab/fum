// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc86cf55ffdc7bc270c42bce6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUICore.DefaultGlassEffectShape.animatableData(DefaultGlassEffectShape)", "EmptyAnimatableData", "{ $0.animatableData } as @Sendable (DefaultGlassEffectShape) -> EmptyAnimatableData", { $0.animatableData } as @Sendable (DefaultGlassEffectShape) -> EmptyAnimatableData, импорт: "SwiftUI")
        добавитьИзменение("SwiftUICore.DefaultGlassEffectShape.animatableData(DefaultGlassEffectShape,EmptyAnimatableData) set", "Void", "{ $0.animatableData = $1 } as @Sendable (inout DefaultGlassEffectShape, EmptyAnimatableData) -> Void", { $0.animatableData = $1 } as @Sendable (inout DefaultGlassEffectShape, EmptyAnimatableData) -> Void, импорт: "SwiftUI")
        добавить("SwiftUICore.DefaultGlassEffectShape.init()", "DefaultGlassEffectShape", "{ DefaultGlassEffectShape() } as @Sendable () -> DefaultGlassEffectShape", { DefaultGlassEffectShape() } as @Sendable () -> DefaultGlassEffectShape, импорт: "SwiftUI")
        добавить("SwiftUICore.DefaultGlassEffectShape.layoutDirectionBehavior(DefaultGlassEffectShape)", "LayoutDirectionBehavior", "{ $0.layoutDirectionBehavior } as @Sendable (DefaultGlassEffectShape) -> LayoutDirectionBehavior", { $0.layoutDirectionBehavior } as @Sendable (DefaultGlassEffectShape) -> LayoutDirectionBehavior, импорт: "SwiftUI")
        добавить("SwiftUICore.DefaultGlassEffectShape.path(DefaultGlassEffectShape,CGRect)", "Path", "{ $0.path(in: $1) } as @Sendable (DefaultGlassEffectShape, CGRect) -> Path", { $0.path(in: $1) } as @Sendable (DefaultGlassEffectShape, CGRect) -> Path, импорт: "SwiftUI")
        добавить("SwiftUICore.DefaultGlassEffectShape.role()", "ShapeRole", "{ DefaultGlassEffectShape.role } as @Sendable () -> ShapeRole", { DefaultGlassEffectShape.role } as @Sendable () -> ShapeRole, импорт: "SwiftUI")
        добавить("SwiftUICore.DefaultGlassEffectShape.sizeThatFits(DefaultGlassEffectShape,ProposedViewSize)", "CGSize", "{ $0.sizeThatFits($1) } as @Sendable (DefaultGlassEffectShape, ProposedViewSize) -> CGSize", { $0.sizeThatFits($1) } as @Sendable (DefaultGlassEffectShape, ProposedViewSize) -> CGSize, импорт: "SwiftUI")
        добавить("SwiftUICore.Glass.!=(Glass,Glass)", "Bool", "{ $0 != $1 } as @Sendable (Glass, Glass) -> Bool", { $0 != $1 } as @Sendable (Glass, Glass) -> Bool, импорт: "SwiftUI")
        добавить("SwiftUICore.Glass.==(Glass,Glass)", "Bool", "{ $0 == $1 } as @Sendable (Glass, Glass) -> Bool", { $0 == $1 } as @Sendable (Glass, Glass) -> Bool, импорт: "SwiftUI")
        добавить("SwiftUICore.Glass.clear()", "Glass", "{ Glass.clear } as @Sendable () -> Glass", { Glass.clear } as @Sendable () -> Glass, импорт: "SwiftUI")
        добавить("SwiftUICore.Glass.identity()", "Glass", "{ Glass.identity } as @Sendable () -> Glass", { Glass.identity } as @Sendable () -> Glass, импорт: "SwiftUI")
        добавить("SwiftUICore.Glass.interactive(Glass,Bool)", "Glass", "{ $0.interactive($1) } as @Sendable (Glass, Bool) -> Glass", { $0.interactive($1) } as @Sendable (Glass, Bool) -> Glass, импорт: "SwiftUI")
        добавить("SwiftUICore.Glass.regular()", "Glass", "{ Glass.regular } as @Sendable () -> Glass", { Glass.regular } as @Sendable () -> Glass, импорт: "SwiftUI")
        добавить("SwiftUICore.Glass.tint(Glass,Color?)", "Glass", "{ $0.tint($1) } as @Sendable (Glass, Color?) -> Glass", { $0.tint($1) } as @Sendable (Glass, Color?) -> Glass, импорт: "SwiftUI")
        добавить("SwiftUICore.GlassEffectTransition.identity()", "GlassEffectTransition", "{ GlassEffectTransition.identity } as @Sendable () -> GlassEffectTransition", { GlassEffectTransition.identity } as @Sendable () -> GlassEffectTransition, импорт: "SwiftUI")
        добавить("SwiftUICore.GlassEffectTransition.matchedGeometry()", "GlassEffectTransition", "{ GlassEffectTransition.matchedGeometry } as @Sendable () -> GlassEffectTransition", { GlassEffectTransition.matchedGeometry } as @Sendable () -> GlassEffectTransition, импорт: "SwiftUI")
        добавить("SwiftUICore.GlassEffectTransition.materialize()", "GlassEffectTransition", "{ GlassEffectTransition.materialize } as @Sendable () -> GlassEffectTransition", { GlassEffectTransition.materialize } as @Sendable () -> GlassEffectTransition, импорт: "SwiftUI")
    }
}
#endif
