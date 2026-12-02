// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import CoreText
import Foundation

extension КаталогAPI {
    mutating func б70587edda71b0a051a4a777f() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreText.CTFrameDraw(CTFrame,CoreGraphics.CGContext)", "Void", "CoreText.CTFrameDraw as @MainActor @Sendable (CTFrame, CoreGraphics.CGContext) -> Void", CoreText.CTFrameDraw as @MainActor @Sendable (CTFrame, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("CoreText.CTFrameGetPath(CTFrame)", "CoreGraphics.CGPath", "CoreText.CTFrameGetPath as @MainActor @Sendable (CTFrame) -> CoreGraphics.CGPath", CoreText.CTFrameGetPath as @MainActor @Sendable (CTFrame) -> CoreGraphics.CGPath, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("CoreText.CTGlyphInfoGetCharacterIdentifier(CTGlyphInfo)", "CoreGraphics.CGFontIndex", "CoreText.CTGlyphInfoGetCharacterIdentifier as @MainActor @Sendable (CTGlyphInfo) -> CoreGraphics.CGFontIndex", CoreText.CTGlyphInfoGetCharacterIdentifier as @MainActor @Sendable (CTGlyphInfo) -> CoreGraphics.CGFontIndex, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("CoreText.CTLineDraw(CTLine,CoreGraphics.CGContext)", "Void", "CoreText.CTLineDraw as @MainActor @Sendable (CTLine, CoreGraphics.CGContext) -> Void", CoreText.CTLineDraw as @MainActor @Sendable (CTLine, CoreGraphics.CGContext) -> Void, зависимости: ["CoreGraphics"], главныйАктор: true)
        добавить("CoreText.CTLineGetImageBounds(CTLine,CoreGraphics.CGContext?)", "CGRect", "CoreText.CTLineGetImageBounds as @MainActor @Sendable (CTLine, CoreGraphics.CGContext?) -> CGRect", CoreText.CTLineGetImageBounds as @MainActor @Sendable (CTLine, CoreGraphics.CGContext?) -> CGRect, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
