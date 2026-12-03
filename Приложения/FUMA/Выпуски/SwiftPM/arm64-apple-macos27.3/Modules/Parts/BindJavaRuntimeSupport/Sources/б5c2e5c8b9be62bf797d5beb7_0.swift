// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import JavaRuntimeSupport

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5c2e5c8b9be62bf797d5beb7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("JavaRuntimeSupport.JRSFontGetRenderingStyleForContext(CoreGraphics.CGContext)", "JRSFontRenderingStyle", "JavaRuntimeSupport.JRSFontGetRenderingStyleForContext as @MainActor @Sendable (CoreGraphics.CGContext) -> JRSFontRenderingStyle", JavaRuntimeSupport.JRSFontGetRenderingStyleForContext as @MainActor @Sendable (CoreGraphics.CGContext) -> JRSFontRenderingStyle, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("JavaRuntimeSupport.JRSFontSetRenderingStyleOnContext(CoreGraphics.CGContext,JRSFontRenderingStyle)", "Void", "JavaRuntimeSupport.JRSFontSetRenderingStyleOnContext as @MainActor @Sendable (CoreGraphics.CGContext, JRSFontRenderingStyle) -> Void", JavaRuntimeSupport.JRSFontSetRenderingStyleOnContext as @MainActor @Sendable (CoreGraphics.CGContext, JRSFontRenderingStyle) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
#endif
