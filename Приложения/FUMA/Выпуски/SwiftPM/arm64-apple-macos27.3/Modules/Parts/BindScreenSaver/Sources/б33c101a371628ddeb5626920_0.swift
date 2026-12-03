// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ScreenSaver

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б33c101a371628ddeb5626920_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScreenSaver.SSCenteredRectInRect(Foundation.NSRect,Foundation.NSRect)", "Foundation.NSRect", "ScreenSaver.SSCenteredRectInRect as @Sendable (Foundation.NSRect, Foundation.NSRect) -> Foundation.NSRect", ScreenSaver.SSCenteredRectInRect as @Sendable (Foundation.NSRect, Foundation.NSRect) -> Foundation.NSRect)
        добавить("ScreenSaver.SSRandomFloatBetween(CGFloat,CGFloat)", "CGFloat", "ScreenSaver.SSRandomFloatBetween as @Sendable (CGFloat, CGFloat) -> CGFloat", ScreenSaver.SSRandomFloatBetween as @Sendable (CGFloat, CGFloat) -> CGFloat)
        добавить("ScreenSaver.SSRandomIntBetween(Int32,Int32)", "Int32", "ScreenSaver.SSRandomIntBetween as @Sendable (Int32, Int32) -> Int32", ScreenSaver.SSRandomIntBetween as @Sendable (Int32, Int32) -> Int32)
        добавить("ScreenSaver.SSRandomPointForSizeWithinRect(Foundation.NSSize,Foundation.NSRect)", "Foundation.NSPoint", "ScreenSaver.SSRandomPointForSizeWithinRect as @Sendable (Foundation.NSSize, Foundation.NSRect) -> Foundation.NSPoint", ScreenSaver.SSRandomPointForSizeWithinRect as @Sendable (Foundation.NSSize, Foundation.NSRect) -> Foundation.NSPoint)
        добавить("ScreenSaver.ScreenSaverDefaults.init(forModuleWithName:String)", "ScreenSaverDefaults?", "{ ScreenSaverDefaults(forModuleWithName: $0) } as @MainActor @Sendable (String) -> ScreenSaverDefaults?", { ScreenSaverDefaults(forModuleWithName: $0) } as @MainActor @Sendable (String) -> ScreenSaverDefaults?, главныйАктор: true)
        добавить("ScreenSaver.ScreenSaverView.animateOneFrame(ScreenSaverView)", "Void", "{ $0.animateOneFrame() } as @MainActor @Sendable (ScreenSaverView) -> Void", { $0.animateOneFrame() } as @MainActor @Sendable (ScreenSaverView) -> Void, главныйАктор: true)
        добавить("ScreenSaver.ScreenSaverView.draw(ScreenSaverView,Foundation.NSRect)", "Void", "{ $0.draw($1) } as @MainActor @Sendable (ScreenSaverView, Foundation.NSRect) -> Void", { $0.draw($1) } as @MainActor @Sendable (ScreenSaverView, Foundation.NSRect) -> Void, главныйАктор: true)
        добавить("ScreenSaver.ScreenSaverView.hasConfigureSheet(ScreenSaverView)", "Bool", "{ $0.hasConfigureSheet } as @MainActor @Sendable (ScreenSaverView) -> Bool", { $0.hasConfigureSheet } as @MainActor @Sendable (ScreenSaverView) -> Bool, главныйАктор: true)
        добавить("ScreenSaver.ScreenSaverView.init(frame:Foundation.NSRect,isPreview:Bool)", "ScreenSaverView?", "{ ScreenSaverView(frame: $0, isPreview: $1) } as @MainActor @Sendable (Foundation.NSRect, Bool) -> ScreenSaverView?", { ScreenSaverView(frame: $0, isPreview: $1) } as @MainActor @Sendable (Foundation.NSRect, Bool) -> ScreenSaverView?, главныйАктор: true)
        добавить("ScreenSaver.ScreenSaverView.isAnimating(ScreenSaverView)", "Bool", "{ $0.isAnimating } as @MainActor @Sendable (ScreenSaverView) -> Bool", { $0.isAnimating } as @MainActor @Sendable (ScreenSaverView) -> Bool, главныйАктор: true)
        добавить("ScreenSaver.ScreenSaverView.isPreview(ScreenSaverView)", "Bool", "{ $0.isPreview } as @MainActor @Sendable (ScreenSaverView) -> Bool", { $0.isPreview } as @MainActor @Sendable (ScreenSaverView) -> Bool, главныйАктор: true)
        добавить("ScreenSaver.ScreenSaverView.performGammaFade()", "Bool", "{ ScreenSaverView.performGammaFade() } as @MainActor @Sendable () -> Bool", { ScreenSaverView.performGammaFade() } as @MainActor @Sendable () -> Bool, главныйАктор: true)
        добавить("ScreenSaver.ScreenSaverView.startAnimation(ScreenSaverView)", "Void", "{ $0.startAnimation() } as @MainActor @Sendable (ScreenSaverView) -> Void", { $0.startAnimation() } as @MainActor @Sendable (ScreenSaverView) -> Void, главныйАктор: true)
        добавить("ScreenSaver.ScreenSaverView.stopAnimation(ScreenSaverView)", "Void", "{ $0.stopAnimation() } as @MainActor @Sendable (ScreenSaverView) -> Void", { $0.stopAnimation() } as @MainActor @Sendable (ScreenSaverView) -> Void, главныйАктор: true)
    }
}
#endif
