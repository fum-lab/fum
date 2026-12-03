// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreText
import Foundation
@MainActor func часть5748(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTCharacterCollection.adobeCNS1()", { CTCharacterCollection.adobeCNS1 } as @Sendable () -> CTCharacterCollection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5751(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTCharacterCollection.init(rawValue:UInt16)", { CTCharacterCollection(rawValue: $0) } as @Sendable (UInt16) -> CTCharacterCollection?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5754(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.standardSort()", { CTFontCollectionCopyOptions.standardSort } as @Sendable () -> CTFontCollectionCopyOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)", { $0.rawValue } as @Sendable (CTFontCollectionCopyOptions) -> UInt32)
    } else {
        try обработать("CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5757(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.init(rawValue:UInt32)", { CTFontCollectionCopyOptions(rawValue: $0) } as @Sendable (UInt32) -> CTFontCollectionCopyOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)", { $0.rawValue } as @Sendable (CTFontCollectionCopyOptions) -> UInt32)
    } else {
        try обработать("CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5760(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.didBegin()", { CTFontDescriptorMatchingState.didBegin } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5763(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5766(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontFormat.bitmap()", { CTFontFormat.bitmap } as @Sendable () -> CTFontFormat)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5769(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontFormat.init(rawValue:UInt32)", { CTFontFormat(rawValue: $0) } as @Sendable (UInt32) -> CTFontFormat?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5772(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.disabled()", { CTFontManagerAutoActivationSetting.disabled } as @Sendable () -> CTFontManagerAutoActivationSetting)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)", { $0.rawValue } as @Sendable (CTFontManagerAutoActivationSetting) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5775(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.init(rawValue:UInt32)", { CTFontManagerAutoActivationSetting(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerAutoActivationSetting?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)", { $0.rawValue } as @Sendable (CTFontManagerAutoActivationSetting) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5778(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerError.alreadyRegistered()", { CTFontManagerError.alreadyRegistered } as @Sendable () -> CTFontManagerError)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerError.rawValue(CTFontManagerError)", { $0.rawValue } as @Sendable (CTFontManagerError) -> Int)
    } else {
        try обработать("CoreText.CTFontManagerError.rawValue(CTFontManagerError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5782(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerError.rawValue(CTFontManagerError)", { $0.rawValue } as @Sendable (CTFontManagerError) -> Int)
    } else {
        try обработать("CoreText.CTFontManagerError.rawValue(CTFontManagerError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5784(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerScope.none()", { CTFontManagerScope.none } as @Sendable () -> CTFontManagerScope)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5787(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerScope.init(rawValue:UInt32)", { CTFontManagerScope(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerScope?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5790(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontOptions.preferSystemFont()", { CTFontOptions.preferSystemFont } as @Sendable () -> CTFontOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOptions.rawValue(CTFontOptions)", { $0.rawValue } as @Sendable (CTFontOptions) -> UInt)
    } else {
        try обработать("CoreText.CTFontOptions.rawValue(CTFontOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5794(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOptions.rawValue(CTFontOptions)", { $0.rawValue } as @Sendable (CTFontOptions) -> UInt)
    } else {
        try обработать("CoreText.CTFontOptions.rawValue(CTFontOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5796(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontOrientation.horizontal()", { CTFontOrientation.horizontal } as @Sendable () -> CTFontOrientation)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOrientation.rawValue(CTFontOrientation)", { $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32)
    } else {
        try обработать("CoreText.CTFontOrientation.rawValue(CTFontOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5799(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontOrientation.init(rawValue:UInt32)", { CTFontOrientation(rawValue: $0) } as @Sendable (UInt32) -> CTFontOrientation?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOrientation.rawValue(CTFontOrientation)", { $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32)
    } else {
        try обработать("CoreText.CTFontOrientation.rawValue(CTFontOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5802(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontStylisticClass.clarendonSerifsClass()", { CTFontStylisticClass.clarendonSerifsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5805(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5808(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.boldTrait()", { CTFontSymbolicTraits.boldTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5811(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5814(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontTableOptions.init(rawValue:UInt32)", { CTFontTableOptions(rawValue: $0) } as @Sendable (UInt32) -> CTFontTableOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontTableOptions.rawValue(CTFontTableOptions)", { $0.rawValue } as @Sendable (CTFontTableOptions) -> UInt32)
    } else {
        try обработать("CoreText.CTFontTableOptions.rawValue(CTFontTableOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5817(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontUIFontType.alertHeader()", { CTFontUIFontType.alertHeader } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5820(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5823(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFramePathFillRule.evenOdd()", { CTFramePathFillRule.evenOdd } as @Sendable () -> CTFramePathFillRule)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)", { $0.rawValue } as @Sendable (CTFramePathFillRule) -> UInt32)
    } else {
        try обработать("CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5826(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFramePathFillRule.init(rawValue:UInt32)", { CTFramePathFillRule(rawValue: $0) } as @Sendable (UInt32) -> CTFramePathFillRule?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)", { $0.rawValue } as @Sendable (CTFramePathFillRule) -> UInt32)
    } else {
        try обработать("CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5829(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFrameProgression.leftToRight()", { CTFrameProgression.leftToRight } as @Sendable () -> CTFrameProgression)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFrameProgression.rawValue(CTFrameProgression)", { $0.rawValue } as @Sendable (CTFrameProgression) -> UInt32)
    } else {
        try обработать("CoreText.CTFrameProgression.rawValue(CTFrameProgression)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5832(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFrameProgression.init(rawValue:UInt32)", { CTFrameProgression(rawValue: $0) } as @Sendable (UInt32) -> CTFrameProgression?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFrameProgression.rawValue(CTFrameProgression)", { $0.rawValue } as @Sendable (CTFrameProgression) -> UInt32)
    } else {
        try обработать("CoreText.CTFrameProgression.rawValue(CTFrameProgression)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5835(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineBoundsOptions.excludeTypographicLeading()", { CTLineBoundsOptions.excludeTypographicLeading } as @Sendable () -> CTLineBoundsOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBoundsOptions.rawValue(CTLineBoundsOptions)", { $0.rawValue } as @Sendable (CTLineBoundsOptions) -> UInt)
    } else {
        try обработать("CoreText.CTLineBoundsOptions.rawValue(CTLineBoundsOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5839(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBoundsOptions.rawValue(CTLineBoundsOptions)", { $0.rawValue } as @Sendable (CTLineBoundsOptions) -> UInt)
    } else {
        try обработать("CoreText.CTLineBoundsOptions.rawValue(CTLineBoundsOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5841(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineBreakMode.byCharWrapping()", { CTLineBreakMode.byCharWrapping } as @Sendable () -> CTLineBreakMode)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5844(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineBreakMode.init(rawValue:UInt8)", { CTLineBreakMode(rawValue: $0) } as @Sendable (UInt8) -> CTLineBreakMode?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5847(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineTruncationType.end()", { CTLineTruncationType.end } as @Sendable () -> CTLineTruncationType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)", { $0.rawValue } as @Sendable (CTLineTruncationType) -> UInt32)
    } else {
        try обработать("CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5850(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineTruncationType.init(rawValue:UInt32)", { CTLineTruncationType(rawValue: $0) } as @Sendable (UInt32) -> CTLineTruncationType?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)", { $0.rawValue } as @Sendable (CTLineTruncationType) -> UInt32)
    } else {
        try обработать("CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5853(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.alignment()", { CTParagraphStyleSpecifier.alignment } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5856(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5859(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyAlignment.auto()", { CTRubyAlignment.auto } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5862(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5865(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyOverhang.auto()", { CTRubyOverhang.auto } as @Sendable () -> CTRubyOverhang)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5868(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyOverhang.init(rawValue:UInt8)", { CTRubyOverhang(rawValue: $0) } as @Sendable (UInt8) -> CTRubyOverhang?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5871(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyPosition.after()", { CTRubyPosition.after } as @Sendable () -> CTRubyPosition)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyPosition.rawValue(CTRubyPosition)", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyPosition.rawValue(CTRubyPosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5874(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyPosition.init(rawValue:UInt8)", { CTRubyPosition(rawValue: $0) } as @Sendable (UInt8) -> CTRubyPosition?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyPosition.rawValue(CTRubyPosition)", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyPosition.rawValue(CTRubyPosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5877(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRunStatus.hasNonIdentityMatrix()", { CTRunStatus.hasNonIdentityMatrix } as @Sendable () -> CTRunStatus)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRunStatus.rawValue(CTRunStatus)", { $0.rawValue } as @Sendable (CTRunStatus) -> UInt32)
    } else {
        try обработать("CoreText.CTRunStatus.rawValue(CTRunStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5880(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRunStatus.init(rawValue:UInt32)", { CTRunStatus(rawValue: $0) } as @Sendable (UInt32) -> CTRunStatus)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRunStatus.rawValue(CTRunStatus)", { $0.rawValue } as @Sendable (CTRunStatus) -> UInt32)
    } else {
        try обработать("CoreText.CTRunStatus.rawValue(CTRunStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5883(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTTextAlignment.center()", { CTTextAlignment.center } as @Sendable () -> CTTextAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTTextAlignment.rawValue(CTTextAlignment)", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTTextAlignment.rawValue(CTTextAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5886(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTTextAlignment.init(rawValue:UInt8)", { CTTextAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTTextAlignment?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTTextAlignment.rawValue(CTTextAlignment)", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTTextAlignment.rawValue(CTTextAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5889(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTUnderlineStyle.double()", { CTUnderlineStyle.double } as @Sendable () -> CTUnderlineStyle)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)", { $0.rawValue } as @Sendable (CTUnderlineStyle) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5892(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTUnderlineStyle.init(rawValue:Int32)", { CTUnderlineStyle(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyle)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)", { $0.rawValue } as @Sendable (CTUnderlineStyle) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5895(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.patternDash()", { CTUnderlineStyleModifiers.patternDash } as @Sendable () -> CTUnderlineStyleModifiers)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5898(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.init(rawValue:Int32)", { CTUnderlineStyleModifiers(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyleModifiers)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5901(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTWritingDirection.leftToRight()", { CTWritingDirection.leftToRight } as @Sendable () -> CTWritingDirection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTWritingDirection.rawValue(CTWritingDirection)", { $0.rawValue } as @Sendable (CTWritingDirection) -> Int8)
    } else {
        try обработать("CoreText.CTWritingDirection.rawValue(CTWritingDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5904(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTWritingDirection.init(rawValue:Int8)", { CTWritingDirection(rawValue: $0) } as @Sendable (Int8) -> CTWritingDirection?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTWritingDirection.rawValue(CTWritingDirection)", { $0.rawValue } as @Sendable (CTWritingDirection) -> Int8)
    } else {
        try обработать("CoreText.CTWritingDirection.rawValue(CTWritingDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
