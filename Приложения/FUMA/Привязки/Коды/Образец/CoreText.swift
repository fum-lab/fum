// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import CoreText
import Foundation

@MainActor func примерCoreText(_ значения: inout [String: String]) {
    let _: Int.Type = CoreFoundation.CFIndex.self
    let _: UInt.Type = CoreFoundation.CFOptionFlags.self
    значения["CoreText.CTCharacterCollection.init(rawValue:UInt16)"] = String(CTCharacterCollection.adobeCNS1.rawValue as UInt16)
    значения["CoreText.CTFontCollectionCopyOptions.init(rawValue:UInt32)"] = String(CTFontCollectionCopyOptions.standardSort.rawValue as UInt32)
    значения["CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)"] = String(CTFontDescriptorMatchingState.didBegin.rawValue as UInt32)
    значения["CoreText.CTFontFormat.init(rawValue:UInt32)"] = String(CTFontFormat.bitmap.rawValue as UInt32)
    значения["CoreText.CTFontManagerAutoActivationSetting.init(rawValue:UInt32)"] = String(CTFontManagerAutoActivationSetting.disabled.rawValue as UInt32)
    значения["CoreText.CTFontManagerError.init(rawValue:CoreFoundation.CFIndex)"] = String(CTFontManagerError.alreadyRegistered.rawValue as Int)
    значения["CoreText.CTFontManagerScope.init(rawValue:UInt32)"] = String(CTFontManagerScope.none.rawValue as UInt32)
    значения["CoreText.CTFontOptions.init(rawValue:CoreFoundation.CFOptionFlags)"] = String(CTFontOptions.preferSystemFont.rawValue as UInt)
    значения["CoreText.CTFontOrientation.init(rawValue:UInt32)"] = String(CTFontOrientation.horizontal.rawValue as UInt32)
    значения["CoreText.CTFontStylisticClass.init(rawValue:UInt32)"] = String(CTFontStylisticClass.clarendonSerifsClass.rawValue as UInt32)
    значения["CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)"] = String(CTFontSymbolicTraits.boldTrait.rawValue as UInt32)
    значения["CoreText.CTFontTableOptions.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CTFontTableOptions(rawValue: n).rawValue }
    значения["CoreText.CTFontUIFontType.init(rawValue:UInt32)"] = String(CTFontUIFontType.alertHeader.rawValue as UInt32)
    значения["CoreText.CTFramePathFillRule.init(rawValue:UInt32)"] = String(CTFramePathFillRule.evenOdd.rawValue as UInt32)
    значения["CoreText.CTFrameProgression.init(rawValue:UInt32)"] = String(CTFrameProgression.leftToRight.rawValue as UInt32)
    значения["CoreText.CTLineBoundsOptions.init(rawValue:CoreFoundation.CFOptionFlags)"] = String(CTLineBoundsOptions.excludeTypographicLeading.rawValue as UInt)
    значения["CoreText.CTLineBreakMode.init(rawValue:UInt8)"] = String(CTLineBreakMode.byCharWrapping.rawValue as UInt8)
    значения["CoreText.CTLineTruncationType.init(rawValue:UInt32)"] = String(CTLineTruncationType.end.rawValue as UInt32)
    значения["CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)"] = String(CTParagraphStyleSpecifier.alignment.rawValue as UInt32)
    значения["CoreText.CTRubyAlignment.init(rawValue:UInt8)"] = String(CTRubyAlignment.auto.rawValue as UInt8)
    значения["CoreText.CTRubyOverhang.init(rawValue:UInt8)"] = String(CTRubyOverhang.auto.rawValue as UInt8)
    значения["CoreText.CTRubyPosition.init(rawValue:UInt8)"] = String(CTRubyPosition.after.rawValue as UInt8)
    значения["CoreText.CTRunStatus.init(rawValue:UInt32)"] = String(CTRunStatus.hasNonIdentityMatrix.rawValue as UInt32)
    значения["CoreText.CTTextAlignment.init(rawValue:UInt8)"] = String(CTTextAlignment.center.rawValue as UInt8)
    значения["CoreText.CTUnderlineStyle.init(rawValue:Int32)"] = String(CTUnderlineStyle.double.rawValue as Int32)
    значения["CoreText.CTUnderlineStyleModifiers.init(rawValue:Int32)"] = String(CTUnderlineStyleModifiers.patternDash.rawValue as Int32)
    значения["CoreText.CTWritingDirection.init(rawValue:Int8)"] = String(CTWritingDirection.leftToRight.rawValue as Int8)
}
