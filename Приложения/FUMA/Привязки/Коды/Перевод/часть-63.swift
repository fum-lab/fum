// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreText
import Foundation
@MainActor func часть6792(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTCharacterCollection.adobeCNS1()", { CTCharacterCollection.adobeCNS1 } as @Sendable () -> CTCharacterCollection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6795(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTCharacterCollection.init(rawValue:UInt16)", { CTCharacterCollection(rawValue: $0) } as @Sendable (UInt16) -> CTCharacterCollection?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)", { $0.rawValue } as @Sendable (CTCharacterCollection) -> UInt16)
    } else {
        try обработать("CoreText.CTCharacterCollection.rawValue(CTCharacterCollection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6798(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.standardSort()", { CTFontCollectionCopyOptions.standardSort } as @Sendable () -> CTFontCollectionCopyOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)", { $0.rawValue } as @Sendable (CTFontCollectionCopyOptions) -> UInt32)
    } else {
        try обработать("CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6801(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.init(rawValue:UInt32)", { CTFontCollectionCopyOptions(rawValue: $0) } as @Sendable (UInt32) -> CTFontCollectionCopyOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)", { $0.rawValue } as @Sendable (CTFontCollectionCopyOptions) -> UInt32)
    } else {
        try обработать("CoreText.CTFontCollectionCopyOptions.rawValue(CTFontCollectionCopyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6804(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.didBegin()", { CTFontDescriptorMatchingState.didBegin } as @Sendable () -> CTFontDescriptorMatchingState)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6807(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.init(rawValue:UInt32)", { CTFontDescriptorMatchingState(rawValue: $0) } as @Sendable (UInt32) -> CTFontDescriptorMatchingState?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)", { $0.rawValue } as @Sendable (CTFontDescriptorMatchingState) -> UInt32)
    } else {
        try обработать("CoreText.CTFontDescriptorMatchingState.rawValue(CTFontDescriptorMatchingState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6810(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontFormat.bitmap()", { CTFontFormat.bitmap } as @Sendable () -> CTFontFormat)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6813(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontFormat.init(rawValue:UInt32)", { CTFontFormat(rawValue: $0) } as @Sendable (UInt32) -> CTFontFormat?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontFormat.rawValue(CTFontFormat)", { $0.rawValue } as @Sendable (CTFontFormat) -> UInt32)
    } else {
        try обработать("CoreText.CTFontFormat.rawValue(CTFontFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6816(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.disabled()", { CTFontManagerAutoActivationSetting.disabled } as @Sendable () -> CTFontManagerAutoActivationSetting)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)", { $0.rawValue } as @Sendable (CTFontManagerAutoActivationSetting) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6819(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.init(rawValue:UInt32)", { CTFontManagerAutoActivationSetting(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerAutoActivationSetting?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)", { $0.rawValue } as @Sendable (CTFontManagerAutoActivationSetting) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerAutoActivationSetting.rawValue(CTFontManagerAutoActivationSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6822(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerError.alreadyRegistered()", { CTFontManagerError.alreadyRegistered } as @Sendable () -> CTFontManagerError)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerError.rawValue(CTFontManagerError)", { $0.rawValue } as @Sendable (CTFontManagerError) -> Int)
    } else {
        try обработать("CoreText.CTFontManagerError.rawValue(CTFontManagerError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6826(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerError.rawValue(CTFontManagerError)", { $0.rawValue } as @Sendable (CTFontManagerError) -> Int)
    } else {
        try обработать("CoreText.CTFontManagerError.rawValue(CTFontManagerError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6828(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerScope.none()", { CTFontManagerScope.none } as @Sendable () -> CTFontManagerScope)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6831(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontManagerScope.init(rawValue:UInt32)", { CTFontManagerScope(rawValue: $0) } as @Sendable (UInt32) -> CTFontManagerScope?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)", { $0.rawValue } as @Sendable (CTFontManagerScope) -> UInt32)
    } else {
        try обработать("CoreText.CTFontManagerScope.rawValue(CTFontManagerScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6834(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontOptions.preferSystemFont()", { CTFontOptions.preferSystemFont } as @Sendable () -> CTFontOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOptions.rawValue(CTFontOptions)", { $0.rawValue } as @Sendable (CTFontOptions) -> UInt)
    } else {
        try обработать("CoreText.CTFontOptions.rawValue(CTFontOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6838(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOptions.rawValue(CTFontOptions)", { $0.rawValue } as @Sendable (CTFontOptions) -> UInt)
    } else {
        try обработать("CoreText.CTFontOptions.rawValue(CTFontOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6840(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontOrientation.horizontal()", { CTFontOrientation.horizontal } as @Sendable () -> CTFontOrientation)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOrientation.rawValue(CTFontOrientation)", { $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32)
    } else {
        try обработать("CoreText.CTFontOrientation.rawValue(CTFontOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6843(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontOrientation.init(rawValue:UInt32)", { CTFontOrientation(rawValue: $0) } as @Sendable (UInt32) -> CTFontOrientation?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontOrientation.rawValue(CTFontOrientation)", { $0.rawValue } as @Sendable (CTFontOrientation) -> UInt32)
    } else {
        try обработать("CoreText.CTFontOrientation.rawValue(CTFontOrientation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6846(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontStylisticClass.clarendonSerifsClass()", { CTFontStylisticClass.clarendonSerifsClass } as @Sendable () -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6849(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontStylisticClass.init(rawValue:UInt32)", { CTFontStylisticClass(rawValue: $0) } as @Sendable (UInt32) -> CTFontStylisticClass)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)", { $0.rawValue } as @Sendable (CTFontStylisticClass) -> UInt32)
    } else {
        try обработать("CoreText.CTFontStylisticClass.rawValue(CTFontStylisticClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6852(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.boldTrait()", { CTFontSymbolicTraits.boldTrait } as @Sendable () -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6855(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontSymbolicTraits.init(rawValue:UInt32)", { CTFontSymbolicTraits(rawValue: $0) } as @Sendable (UInt32) -> CTFontSymbolicTraits)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)", { $0.rawValue } as @Sendable (CTFontSymbolicTraits) -> UInt32)
    } else {
        try обработать("CoreText.CTFontSymbolicTraits.rawValue(CTFontSymbolicTraits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6858(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontTableOptions.init(rawValue:UInt32)", { CTFontTableOptions(rawValue: $0) } as @Sendable (UInt32) -> CTFontTableOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontTableOptions.rawValue(CTFontTableOptions)", { $0.rawValue } as @Sendable (CTFontTableOptions) -> UInt32)
    } else {
        try обработать("CoreText.CTFontTableOptions.rawValue(CTFontTableOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6861(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontUIFontType.alertHeader()", { CTFontUIFontType.alertHeader } as @Sendable () -> CTFontUIFontType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6864(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFontUIFontType.init(rawValue:UInt32)", { CTFontUIFontType(rawValue: $0) } as @Sendable (UInt32) -> CTFontUIFontType?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)", { $0.rawValue } as @Sendable (CTFontUIFontType) -> UInt32)
    } else {
        try обработать("CoreText.CTFontUIFontType.rawValue(CTFontUIFontType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6867(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFramePathFillRule.evenOdd()", { CTFramePathFillRule.evenOdd } as @Sendable () -> CTFramePathFillRule)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)", { $0.rawValue } as @Sendable (CTFramePathFillRule) -> UInt32)
    } else {
        try обработать("CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6870(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFramePathFillRule.init(rawValue:UInt32)", { CTFramePathFillRule(rawValue: $0) } as @Sendable (UInt32) -> CTFramePathFillRule?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)", { $0.rawValue } as @Sendable (CTFramePathFillRule) -> UInt32)
    } else {
        try обработать("CoreText.CTFramePathFillRule.rawValue(CTFramePathFillRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6873(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFrameProgression.leftToRight()", { CTFrameProgression.leftToRight } as @Sendable () -> CTFrameProgression)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFrameProgression.rawValue(CTFrameProgression)", { $0.rawValue } as @Sendable (CTFrameProgression) -> UInt32)
    } else {
        try обработать("CoreText.CTFrameProgression.rawValue(CTFrameProgression)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6876(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTFrameProgression.init(rawValue:UInt32)", { CTFrameProgression(rawValue: $0) } as @Sendable (UInt32) -> CTFrameProgression?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTFrameProgression.rawValue(CTFrameProgression)", { $0.rawValue } as @Sendable (CTFrameProgression) -> UInt32)
    } else {
        try обработать("CoreText.CTFrameProgression.rawValue(CTFrameProgression)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6879(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineBoundsOptions.excludeTypographicLeading()", { CTLineBoundsOptions.excludeTypographicLeading } as @Sendable () -> CTLineBoundsOptions)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBoundsOptions.rawValue(CTLineBoundsOptions)", { $0.rawValue } as @Sendable (CTLineBoundsOptions) -> UInt)
    } else {
        try обработать("CoreText.CTLineBoundsOptions.rawValue(CTLineBoundsOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6883(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBoundsOptions.rawValue(CTLineBoundsOptions)", { $0.rawValue } as @Sendable (CTLineBoundsOptions) -> UInt)
    } else {
        try обработать("CoreText.CTLineBoundsOptions.rawValue(CTLineBoundsOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6885(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineBreakMode.byCharWrapping()", { CTLineBreakMode.byCharWrapping } as @Sendable () -> CTLineBreakMode)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6888(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineBreakMode.init(rawValue:UInt8)", { CTLineBreakMode(rawValue: $0) } as @Sendable (UInt8) -> CTLineBreakMode?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)", { $0.rawValue } as @Sendable (CTLineBreakMode) -> UInt8)
    } else {
        try обработать("CoreText.CTLineBreakMode.rawValue(CTLineBreakMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6891(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineTruncationType.end()", { CTLineTruncationType.end } as @Sendable () -> CTLineTruncationType)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)", { $0.rawValue } as @Sendable (CTLineTruncationType) -> UInt32)
    } else {
        try обработать("CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6894(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTLineTruncationType.init(rawValue:UInt32)", { CTLineTruncationType(rawValue: $0) } as @Sendable (UInt32) -> CTLineTruncationType?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)", { $0.rawValue } as @Sendable (CTLineTruncationType) -> UInt32)
    } else {
        try обработать("CoreText.CTLineTruncationType.rawValue(CTLineTruncationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6897(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.alignment()", { CTParagraphStyleSpecifier.alignment } as @Sendable () -> CTParagraphStyleSpecifier)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6900(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.init(rawValue:UInt32)", { CTParagraphStyleSpecifier(rawValue: $0) } as @Sendable (UInt32) -> CTParagraphStyleSpecifier?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)", { $0.rawValue } as @Sendable (CTParagraphStyleSpecifier) -> UInt32)
    } else {
        try обработать("CoreText.CTParagraphStyleSpecifier.rawValue(CTParagraphStyleSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6903(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyAlignment.auto()", { CTRubyAlignment.auto } as @Sendable () -> CTRubyAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6906(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyAlignment.init(rawValue:UInt8)", { CTRubyAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTRubyAlignment?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)", { $0.rawValue } as @Sendable (CTRubyAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyAlignment.rawValue(CTRubyAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6909(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyOverhang.auto()", { CTRubyOverhang.auto } as @Sendable () -> CTRubyOverhang)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6912(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyOverhang.init(rawValue:UInt8)", { CTRubyOverhang(rawValue: $0) } as @Sendable (UInt8) -> CTRubyOverhang?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)", { $0.rawValue } as @Sendable (CTRubyOverhang) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyOverhang.rawValue(CTRubyOverhang)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6915(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyPosition.after()", { CTRubyPosition.after } as @Sendable () -> CTRubyPosition)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyPosition.rawValue(CTRubyPosition)", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyPosition.rawValue(CTRubyPosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6918(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRubyPosition.init(rawValue:UInt8)", { CTRubyPosition(rawValue: $0) } as @Sendable (UInt8) -> CTRubyPosition?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRubyPosition.rawValue(CTRubyPosition)", { $0.rawValue } as @Sendable (CTRubyPosition) -> UInt8)
    } else {
        try обработать("CoreText.CTRubyPosition.rawValue(CTRubyPosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6921(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRunStatus.hasNonIdentityMatrix()", { CTRunStatus.hasNonIdentityMatrix } as @Sendable () -> CTRunStatus)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRunStatus.rawValue(CTRunStatus)", { $0.rawValue } as @Sendable (CTRunStatus) -> UInt32)
    } else {
        try обработать("CoreText.CTRunStatus.rawValue(CTRunStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6924(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTRunStatus.init(rawValue:UInt32)", { CTRunStatus(rawValue: $0) } as @Sendable (UInt32) -> CTRunStatus)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTRunStatus.rawValue(CTRunStatus)", { $0.rawValue } as @Sendable (CTRunStatus) -> UInt32)
    } else {
        try обработать("CoreText.CTRunStatus.rawValue(CTRunStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6927(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTTextAlignment.center()", { CTTextAlignment.center } as @Sendable () -> CTTextAlignment)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTTextAlignment.rawValue(CTTextAlignment)", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTTextAlignment.rawValue(CTTextAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6930(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTTextAlignment.init(rawValue:UInt8)", { CTTextAlignment(rawValue: $0) } as @Sendable (UInt8) -> CTTextAlignment?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTTextAlignment.rawValue(CTTextAlignment)", { $0.rawValue } as @Sendable (CTTextAlignment) -> UInt8)
    } else {
        try обработать("CoreText.CTTextAlignment.rawValue(CTTextAlignment)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6933(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTUnderlineStyle.double()", { CTUnderlineStyle.double } as @Sendable () -> CTUnderlineStyle)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)", { $0.rawValue } as @Sendable (CTUnderlineStyle) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6936(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTUnderlineStyle.init(rawValue:Int32)", { CTUnderlineStyle(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyle)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)", { $0.rawValue } as @Sendable (CTUnderlineStyle) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyle.rawValue(CTUnderlineStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6939(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.patternDash()", { CTUnderlineStyleModifiers.patternDash } as @Sendable () -> CTUnderlineStyleModifiers)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6942(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.init(rawValue:Int32)", { CTUnderlineStyleModifiers(rawValue: $0) } as @Sendable (Int32) -> CTUnderlineStyleModifiers)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)", { $0.rawValue } as @Sendable (CTUnderlineStyleModifiers) -> Int32)
    } else {
        try обработать("CoreText.CTUnderlineStyleModifiers.rawValue(CTUnderlineStyleModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6945(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTWritingDirection.leftToRight()", { CTWritingDirection.leftToRight } as @Sendable () -> CTWritingDirection)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTWritingDirection.rawValue(CTWritingDirection)", { $0.rawValue } as @Sendable (CTWritingDirection) -> Int8)
    } else {
        try обработать("CoreText.CTWritingDirection.rawValue(CTWritingDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6948(_ память: inout ПамятьAPI) throws {
    try выполнить(&память, "CoreText.CTWritingDirection.init(rawValue:Int8)", { CTWritingDirection(rawValue: $0) } as @Sendable (Int8) -> CTWritingDirection?)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreText.CTWritingDirection.rawValue(CTWritingDirection)", { $0.rawValue } as @Sendable (CTWritingDirection) -> Int8)
    } else {
        try обработать("CoreText.CTWritingDirection.rawValue(CTWritingDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
