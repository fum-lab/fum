// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreText
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreText() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", "UInt16", "{ $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
        добавить("CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontCollectionCopyOptions) -> UInt32", { $0.rawValue } as @Sendable (CTFontCollectionCopyOptions) -> UInt32)
        добавить("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
        добавить("CoreText.CTFontFormat.rawValue(CTFontFormat)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontFormat) -> UInt32", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
        добавить("CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontManagerAutoActivationSetting) -> UInt32", { $0.rawValue } as @Sendable (CTFontManagerAutoActivationSetting) -> UInt32)
        добавить("CoreText.CTFontManagerError.rawValue(CTFontManagerError)", "Int", "{ $0.rawValue } as @Sendable (CTFontManagerError) -> Int", { $0.rawValue } as @Sendable (CTFontManagerError) -> Int)
        добавить("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
        добавить("CoreText.CTFontOptions.rawValue(CTFontOptions)", "UInt", "{ $0.rawValue } as @Sendable (CTFontOptions) -> UInt", { $0.rawValue } as @Sendable (CTFontOptions) -> UInt)
        добавить("CoreText.CTFontOrientation.rawValue(CTFontOrientation)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32", { $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32)
        добавить("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
        добавить("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
        добавить("CoreText.CTFontTableOptions.rawValue(CTFontTableOptions)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontTableOptions) -> UInt32", { $0.rawValue } as @Sendable (CTFontTableOptions) -> UInt32)
        добавить("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", "UInt32", "{ $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
        добавить("CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)", "UInt32", "{ $0.rawValue } as @Sendable (CTFramePathFillRule) -> UInt32", { $0.rawValue } as @Sendable (CTFramePathFillRule) -> UInt32)
        добавить("CoreText.CTFrameProgression.rawValue(CTFrameProgression)", "UInt32", "{ $0.rawValue } as @Sendable (CTFrameProgression) -> UInt32", { $0.rawValue } as @Sendable (CTFrameProgression) -> UInt32)
        добавить("CoreText.CTLineBoundsOptions.rawValue(CTLineBoundsOptions)", "UInt", "{ $0.rawValue } as @Sendable (CTLineBoundsOptions) -> UInt", { $0.rawValue } as @Sendable (CTLineBoundsOptions) -> UInt)
        добавить("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", "UInt8", "{ $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
        добавить("CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)", "UInt32", "{ $0.rawValue } as @Sendable (CTLineTruncationType) -> UInt32", { $0.rawValue } as @Sendable (CTLineTruncationType) -> UInt32)
        добавить("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", "UInt32", "{ $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
        добавить("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", "UInt8", "{ $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
        добавить("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", "UInt8", "{ $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
        добавить("CoreText.CTRubyPosition.rawValue(CTRubyPosition)", "UInt8", "{ $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
        добавить("CoreText.CTRunStatus.rawValue(CTRunStatus)", "UInt32", "{ $0.rawValue } as @Sendable (CTRunStatus) -> UInt32", { $0.rawValue } as @Sendable (CTRunStatus) -> UInt32)
        добавить("CoreText.CTTextAlignment.rawValue(CTTextAlignment)", "UInt8", "{ $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
        добавить("CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)", "Int32", "{ $0.rawValue } as @Sendable (CTUnderlineStyle) -> Int32", { $0.rawValue } as @Sendable (CTUnderlineStyle) -> Int32)
        добавить("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", "Int32", "{ $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
        добавить("CoreText.CTWritingDirection.rawValue(CTWritingDirection)", "Int8", "{ $0.rawValue } as @Sendable (CTWritingDirection) -> Int8", { $0.rawValue } as @Sendable (CTWritingDirection) -> Int8)
    }
}
#endif
