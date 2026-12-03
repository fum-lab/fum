// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import QuartzCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1eca619c83c5b601f30a6780_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSAnimationContext.timingFunction(NSAnimationContext)", "QuartzCore.CAMediaTimingFunction?", "{ $0.timingFunction } as @MainActor @Sendable (NSAnimationContext) -> QuartzCore.CAMediaTimingFunction?", { $0.timingFunction } as @MainActor @Sendable (NSAnimationContext) -> QuartzCore.CAMediaTimingFunction?, зависимости: ["QuartzCore"], главныйАктор: true)
        добавитьИзменение("AppKit.NSAnimationContext.timingFunction(NSAnimationContext,QuartzCore.CAMediaTimingFunction?) set", "Void", "{ $0.timingFunction = $1 } as @MainActor @Sendable (inout NSAnimationContext, QuartzCore.CAMediaTimingFunction?) -> Void", { $0.timingFunction = $1 } as @MainActor @Sendable (inout NSAnimationContext, QuartzCore.CAMediaTimingFunction?) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("AppKit.NSView.layer(NSView)", "QuartzCore.CALayer?", "{ $0.layer } as @MainActor @Sendable (NSView) -> QuartzCore.CALayer?", { $0.layer } as @MainActor @Sendable (NSView) -> QuartzCore.CALayer?, зависимости: ["QuartzCore"], главныйАктор: true)
        добавитьИзменение("AppKit.NSView.layer(NSView,QuartzCore.CALayer?) set", "Void", "{ $0.layer = $1 } as @MainActor @Sendable (inout NSView, QuartzCore.CALayer?) -> Void", { $0.layer = $1 } as @MainActor @Sendable (inout NSView, QuartzCore.CALayer?) -> Void, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("AppKit.NSView.makeBackingLayer(NSView)", "QuartzCore.CALayer", "{ $0.makeBackingLayer() } as @MainActor @Sendable (NSView) -> QuartzCore.CALayer", { $0.makeBackingLayer() } as @MainActor @Sendable (NSView) -> QuartzCore.CALayer, зависимости: ["QuartzCore"], главныйАктор: true)
    }
}
#endif
