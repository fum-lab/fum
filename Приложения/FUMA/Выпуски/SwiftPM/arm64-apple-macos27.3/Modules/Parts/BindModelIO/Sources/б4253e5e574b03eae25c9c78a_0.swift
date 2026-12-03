// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import ModelIO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4253e5e574b03eae25c9c78a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ModelIO.MDLCheckerboardTexture.color1(MDLCheckerboardTexture)", "CoreGraphics.CGColor?", "{ $0.color1 } as @MainActor @Sendable (MDLCheckerboardTexture) -> CoreGraphics.CGColor?", { $0.color1 } as @MainActor @Sendable (MDLCheckerboardTexture) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("ModelIO.MDLCheckerboardTexture.color1(MDLCheckerboardTexture,CoreGraphics.CGColor?) set", "Void", "{ $0.color1 = $1 } as @MainActor @Sendable (inout MDLCheckerboardTexture, CoreGraphics.CGColor?) -> Void", { $0.color1 = $1 } as @MainActor @Sendable (inout MDLCheckerboardTexture, CoreGraphics.CGColor?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ModelIO.MDLCheckerboardTexture.color2(MDLCheckerboardTexture)", "CoreGraphics.CGColor?", "{ $0.color2 } as @MainActor @Sendable (MDLCheckerboardTexture) -> CoreGraphics.CGColor?", { $0.color2 } as @MainActor @Sendable (MDLCheckerboardTexture) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("ModelIO.MDLCheckerboardTexture.color2(MDLCheckerboardTexture,CoreGraphics.CGColor?) set", "Void", "{ $0.color2 = $1 } as @MainActor @Sendable (inout MDLCheckerboardTexture, CoreGraphics.CGColor?) -> Void", { $0.color2 = $1 } as @MainActor @Sendable (inout MDLCheckerboardTexture, CoreGraphics.CGColor?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ModelIO.MDLMaterialProperty.color(MDLMaterialProperty)", "CoreGraphics.CGColor?", "{ $0.color } as @MainActor @Sendable (MDLMaterialProperty) -> CoreGraphics.CGColor?", { $0.color } as @MainActor @Sendable (MDLMaterialProperty) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("ModelIO.MDLMaterialProperty.color(MDLMaterialProperty,CoreGraphics.CGColor?) set", "Void", "{ $0.color = $1 } as @MainActor @Sendable (inout MDLMaterialProperty, CoreGraphics.CGColor?) -> Void", { $0.color = $1 } as @MainActor @Sendable (inout MDLMaterialProperty, CoreGraphics.CGColor?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ModelIO.MDLMaterialProperty.init(name:String,semantic:MDLMaterialSemantic,color:CoreGraphics.CGColor)", "MDLMaterialProperty", "{ MDLMaterialProperty(name: $0, semantic: $1, color: $2) } as @MainActor @Sendable (String, MDLMaterialSemantic, CoreGraphics.CGColor) -> MDLMaterialProperty", { MDLMaterialProperty(name: $0, semantic: $1, color: $2) } as @MainActor @Sendable (String, MDLMaterialSemantic, CoreGraphics.CGColor) -> MDLMaterialProperty, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ModelIO.MDLPhysicallyPlausibleLight.color(MDLPhysicallyPlausibleLight)", "CoreGraphics.CGColor?", "{ $0.color } as @MainActor @Sendable (MDLPhysicallyPlausibleLight) -> CoreGraphics.CGColor?", { $0.color } as @MainActor @Sendable (MDLPhysicallyPlausibleLight) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("ModelIO.MDLPhysicallyPlausibleLight.color(MDLPhysicallyPlausibleLight,CoreGraphics.CGColor?) set", "Void", "{ $0.color = $1 } as @MainActor @Sendable (inout MDLPhysicallyPlausibleLight, CoreGraphics.CGColor?) -> Void", { $0.color = $1 } as @MainActor @Sendable (inout MDLPhysicallyPlausibleLight, CoreGraphics.CGColor?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("ModelIO.MDLSkyCubeTexture.groundColor(MDLSkyCubeTexture)", "CoreGraphics.CGColor?", "{ $0.groundColor } as @MainActor @Sendable (MDLSkyCubeTexture) -> CoreGraphics.CGColor?", { $0.groundColor } as @MainActor @Sendable (MDLSkyCubeTexture) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавитьИзменение("ModelIO.MDLSkyCubeTexture.groundColor(MDLSkyCubeTexture,CoreGraphics.CGColor?) set", "Void", "{ $0.groundColor = $1 } as @MainActor @Sendable (inout MDLSkyCubeTexture, CoreGraphics.CGColor?) -> Void", { $0.groundColor = $1 } as @MainActor @Sendable (inout MDLSkyCubeTexture, CoreGraphics.CGColor?) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
