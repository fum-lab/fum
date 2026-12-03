// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import CoreText
import Foundation

@MainActor func примерCoreText(_ числа: inout [String: String]) {
    let _: Int.Type = CoreFoundation.CFIndex.self
    let _: UInt.Type = CoreFoundation.CFOptionFlags.self
    числа["CoreText.CTCharacterCollection.init(rawValue:UInt16)"] = String(CTCharacterCollection.adobeCNS1.rawValue as UInt16)
    числа["CoreText.CTFontCollectionCopyOptions.init(rawValue:UInt32)"] = String(CTFontCollectionCopyOptions.standardSort.rawValue as UInt32)
    числа["CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)"] = String(CTFontDescriptorMatchingState.didBegin.rawValue as UInt32)
    числа["CoreText.CTFontFormat.init(rawValue:UInt32)"] = String(CTFontFormat.bitmap.rawValue as UInt32)
    числа["CoreText.CTFontManagerAutoActivationSetting.init(rawValue:UInt32)"] = String(CTFontManagerAutoActivationSetting.disabled.rawValue as UInt32)
    числа["CoreText.CTFontManagerError.init(rawValue:CoreFoundation.CFIndex)"] = String(CTFontManagerError.alreadyRegistered.rawValue as Int)
    числа["CoreText.CTFontManagerScope.init(rawValue:UInt32)"] = String(CTFontManagerScope.none.rawValue as UInt32)
    числа["CoreText.CTFontOptions.init(rawValue:CoreFoundation.CFOptionFlags)"] = String(CTFontOptions.preferSystemFont.rawValue as UInt)
    числа["CoreText.CTFontOrientation.init(rawValue:UInt32)"] = String(CTFontOrientation.horizontal.rawValue as UInt32)
    числа["CoreText.CTFontStylisticClass.init(rawValue:UInt32)"] = String(CTFontStylisticClass.clarendonSerifsClass.rawValue as UInt32)
    числа["CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)"] = String(CTFontSymbolicTraits.boldTrait.rawValue as UInt32)
    числа["CoreText.CTFontTableOptions.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CTFontTableOptions(rawValue: n).rawValue }
    числа["CoreText.CTFontUIFontType.init(rawValue:UInt32)"] = String(CTFontUIFontType.alertHeader.rawValue as UInt32)
    числа["CoreText.CTFramePathFillRule.init(rawValue:UInt32)"] = String(CTFramePathFillRule.evenOdd.rawValue as UInt32)
    числа["CoreText.CTFrameProgression.init(rawValue:UInt32)"] = String(CTFrameProgression.leftToRight.rawValue as UInt32)
    числа["CoreText.CTLineBoundsOptions.init(rawValue:CoreFoundation.CFOptionFlags)"] = String(CTLineBoundsOptions.excludeTypographicLeading.rawValue as UInt)
    числа["CoreText.CTLineBreakMode.init(rawValue:UInt8)"] = String(CTLineBreakMode.byCharWrapping.rawValue as UInt8)
    числа["CoreText.CTLineTruncationType.init(rawValue:UInt32)"] = String(CTLineTruncationType.end.rawValue as UInt32)
    числа["CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)"] = String(CTParagraphStyleSpecifier.alignment.rawValue as UInt32)
    числа["CoreText.CTRubyAlignment.init(rawValue:UInt8)"] = String(CTRubyAlignment.auto.rawValue as UInt8)
    числа["CoreText.CTRubyOverhang.init(rawValue:UInt8)"] = String(CTRubyOverhang.auto.rawValue as UInt8)
    числа["CoreText.CTRubyPosition.init(rawValue:UInt8)"] = String(CTRubyPosition.after.rawValue as UInt8)
    числа["CoreText.CTRunStatus.init(rawValue:UInt32)"] = String(CTRunStatus.hasNonIdentityMatrix.rawValue as UInt32)
    числа["CoreText.CTTextAlignment.init(rawValue:UInt8)"] = String(CTTextAlignment.center.rawValue as UInt8)
    числа["CoreText.CTUnderlineStyle.init(rawValue:Int32)"] = String(CTUnderlineStyle.double.rawValue as Int32)
    числа["CoreText.CTUnderlineStyleModifiers.init(rawValue:Int32)"] = String(CTUnderlineStyleModifiers.patternDash.rawValue as Int32)
    числа["CoreText.CTWritingDirection.init(rawValue:Int8)"] = String(CTWritingDirection.leftToRight.rawValue as Int8)
}
