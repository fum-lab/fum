// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreFoundation() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreFoundation.CFCalendarUnit.rawValue(CFCalendarUnit)", "UInt", "{ $0.rawValue } as @Sendable (CFCalendarUnit) -> UInt", { $0.rawValue } as @Sendable (CFCalendarUnit) -> UInt)
        добавить("CoreFoundation.CFCharacterSetPredefinedSet.rawValue(CFCharacterSetPredefinedSet)", "Int", "{ $0.rawValue } as @Sendable (CFCharacterSetPredefinedSet) -> Int", { $0.rawValue } as @Sendable (CFCharacterSetPredefinedSet) -> Int)
        добавить("CoreFoundation.CFComparisonResult.rawValue(CFComparisonResult)", "Int", "{ $0.rawValue } as @Sendable (CFComparisonResult) -> Int", { $0.rawValue } as @Sendable (CFComparisonResult) -> Int)
        добавить("CoreFoundation.CFDataSearchFlags.rawValue(CFDataSearchFlags)", "UInt", "{ $0.rawValue } as @Sendable (CFDataSearchFlags) -> UInt", { $0.rawValue } as @Sendable (CFDataSearchFlags) -> UInt)
        добавить("CoreFoundation.CFDateFormatterStyle.rawValue(CFDateFormatterStyle)", "Int", "{ $0.rawValue } as @Sendable (CFDateFormatterStyle) -> Int", { $0.rawValue } as @Sendable (CFDateFormatterStyle) -> Int)
        добавить("CoreFoundation.CFFileSecurityClearOptions.rawValue(CFFileSecurityClearOptions)", "UInt", "{ $0.rawValue } as @Sendable (CFFileSecurityClearOptions) -> UInt", { $0.rawValue } as @Sendable (CFFileSecurityClearOptions) -> UInt)
        добавить("CoreFoundation.CFGregorianUnitFlags.rawValue(CFGregorianUnitFlags)", "UInt", "{ $0.rawValue } as @Sendable (CFGregorianUnitFlags) -> UInt", { $0.rawValue } as @Sendable (CFGregorianUnitFlags) -> UInt)
        добавить("CoreFoundation.CFISO8601DateFormatOptions.rawValue(CFISO8601DateFormatOptions)", "UInt", "{ $0.rawValue } as @Sendable (CFISO8601DateFormatOptions) -> UInt", { $0.rawValue } as @Sendable (CFISO8601DateFormatOptions) -> UInt)
        добавить("CoreFoundation.CFLocaleLanguageDirection.rawValue(CFLocaleLanguageDirection)", "Int", "{ $0.rawValue } as @Sendable (CFLocaleLanguageDirection) -> Int", { $0.rawValue } as @Sendable (CFLocaleLanguageDirection) -> Int)
        добавить("CoreFoundation.CFNotificationSuspensionBehavior.rawValue(CFNotificationSuspensionBehavior)", "Int", "{ $0.rawValue } as @Sendable (CFNotificationSuspensionBehavior) -> Int", { $0.rawValue } as @Sendable (CFNotificationSuspensionBehavior) -> Int)
        добавить("CoreFoundation.CFNumberFormatterOptionFlags.rawValue(CFNumberFormatterOptionFlags)", "UInt", "{ $0.rawValue } as @Sendable (CFNumberFormatterOptionFlags) -> UInt", { $0.rawValue } as @Sendable (CFNumberFormatterOptionFlags) -> UInt)
        добавить("CoreFoundation.CFNumberFormatterPadPosition.rawValue(CFNumberFormatterPadPosition)", "Int", "{ $0.rawValue } as @Sendable (CFNumberFormatterPadPosition) -> Int", { $0.rawValue } as @Sendable (CFNumberFormatterPadPosition) -> Int)
        добавить("CoreFoundation.CFNumberFormatterRoundingMode.rawValue(CFNumberFormatterRoundingMode)", "Int", "{ $0.rawValue } as @Sendable (CFNumberFormatterRoundingMode) -> Int", { $0.rawValue } as @Sendable (CFNumberFormatterRoundingMode) -> Int)
        добавить("CoreFoundation.CFNumberFormatterStyle.rawValue(CFNumberFormatterStyle)", "Int", "{ $0.rawValue } as @Sendable (CFNumberFormatterStyle) -> Int", { $0.rawValue } as @Sendable (CFNumberFormatterStyle) -> Int)
        добавить("CoreFoundation.CFNumberType.rawValue(CFNumberType)", "Int", "{ $0.rawValue } as @Sendable (CFNumberType) -> Int", { $0.rawValue } as @Sendable (CFNumberType) -> Int)
        добавить("CoreFoundation.CFPropertyListFormat.rawValue(CFPropertyListFormat)", "Int", "{ $0.rawValue } as @Sendable (CFPropertyListFormat) -> Int", { $0.rawValue } as @Sendable (CFPropertyListFormat) -> Int)
        добавить("CoreFoundation.CFPropertyListMutabilityOptions.rawValue(CFPropertyListMutabilityOptions)", "UInt", "{ $0.rawValue } as @Sendable (CFPropertyListMutabilityOptions) -> UInt", { $0.rawValue } as @Sendable (CFPropertyListMutabilityOptions) -> UInt)
        добавить("CoreFoundation.CFRunLoopActivity.rawValue(CFRunLoopActivity)", "UInt", "{ $0.rawValue } as @Sendable (CFRunLoopActivity) -> UInt", { $0.rawValue } as @Sendable (CFRunLoopActivity) -> UInt)
        добавить("CoreFoundation.CFRunLoopRunResult.rawValue(CFRunLoopRunResult)", "Int32", "{ $0.rawValue } as @Sendable (CFRunLoopRunResult) -> Int32", { $0.rawValue } as @Sendable (CFRunLoopRunResult) -> Int32)
        добавить("CoreFoundation.CFSocketCallBackType.rawValue(CFSocketCallBackType)", "UInt", "{ $0.rawValue } as @Sendable (CFSocketCallBackType) -> UInt", { $0.rawValue } as @Sendable (CFSocketCallBackType) -> UInt)
        добавить("CoreFoundation.CFSocketError.rawValue(CFSocketError)", "Int", "{ $0.rawValue } as @Sendable (CFSocketError) -> Int", { $0.rawValue } as @Sendable (CFSocketError) -> Int)
        добавить("CoreFoundation.CFStreamErrorDomain.rawValue(CFStreamErrorDomain)", "Int", "{ $0.rawValue } as @Sendable (CFStreamErrorDomain) -> Int", { $0.rawValue } as @Sendable (CFStreamErrorDomain) -> Int)
        добавить("CoreFoundation.CFStreamEventType.rawValue(CFStreamEventType)", "UInt", "{ $0.rawValue } as @Sendable (CFStreamEventType) -> UInt", { $0.rawValue } as @Sendable (CFStreamEventType) -> UInt)
        добавить("CoreFoundation.CFStreamStatus.rawValue(CFStreamStatus)", "Int", "{ $0.rawValue } as @Sendable (CFStreamStatus) -> Int", { $0.rawValue } as @Sendable (CFStreamStatus) -> Int)
        добавить("CoreFoundation.CFStringBuiltInEncodings.rawValue(CFStringBuiltInEncodings)", "UInt32", "{ $0.rawValue } as @Sendable (CFStringBuiltInEncodings) -> UInt32", { $0.rawValue } as @Sendable (CFStringBuiltInEncodings) -> UInt32)
        добавить("CoreFoundation.CFStringCompareFlags.rawValue(CFStringCompareFlags)", "UInt", "{ $0.rawValue } as @Sendable (CFStringCompareFlags) -> UInt", { $0.rawValue } as @Sendable (CFStringCompareFlags) -> UInt)
        добавить("CoreFoundation.CFStringEncodings.rawValue(CFStringEncodings)", "Int", "{ $0.rawValue } as @Sendable (CFStringEncodings) -> Int", { $0.rawValue } as @Sendable (CFStringEncodings) -> Int)
        добавить("CoreFoundation.CFStringNormalizationForm.rawValue(CFStringNormalizationForm)", "Int", "{ $0.rawValue } as @Sendable (CFStringNormalizationForm) -> Int", { $0.rawValue } as @Sendable (CFStringNormalizationForm) -> Int)
        добавить("CoreFoundation.CFStringTokenizerTokenType.rawValue(CFStringTokenizerTokenType)", "UInt", "{ $0.rawValue } as @Sendable (CFStringTokenizerTokenType) -> UInt", { $0.rawValue } as @Sendable (CFStringTokenizerTokenType) -> UInt)
        добавить("CoreFoundation.CFTimeZoneNameStyle.rawValue(CFTimeZoneNameStyle)", "Int", "{ $0.rawValue } as @Sendable (CFTimeZoneNameStyle) -> Int", { $0.rawValue } as @Sendable (CFTimeZoneNameStyle) -> Int)
        добавить("CoreFoundation.CFURLBookmarkCreationOptions.rawValue(CFURLBookmarkCreationOptions)", "UInt", "{ $0.rawValue } as @Sendable (CFURLBookmarkCreationOptions) -> UInt", { $0.rawValue } as @Sendable (CFURLBookmarkCreationOptions) -> UInt)
        добавить("CoreFoundation.CFURLBookmarkResolutionOptions.rawValue(CFURLBookmarkResolutionOptions)", "UInt", "{ $0.rawValue } as @Sendable (CFURLBookmarkResolutionOptions) -> UInt", { $0.rawValue } as @Sendable (CFURLBookmarkResolutionOptions) -> UInt)
        добавить("CoreFoundation.CFURLComponentType.rawValue(CFURLComponentType)", "Int", "{ $0.rawValue } as @Sendable (CFURLComponentType) -> Int", { $0.rawValue } as @Sendable (CFURLComponentType) -> Int)
        добавить("CoreFoundation.CFURLEnumeratorOptions.rawValue(CFURLEnumeratorOptions)", "UInt", "{ $0.rawValue } as @Sendable (CFURLEnumeratorOptions) -> UInt", { $0.rawValue } as @Sendable (CFURLEnumeratorOptions) -> UInt)
        добавить("CoreFoundation.CFURLEnumeratorResult.rawValue(CFURLEnumeratorResult)", "Int", "{ $0.rawValue } as @Sendable (CFURLEnumeratorResult) -> Int", { $0.rawValue } as @Sendable (CFURLEnumeratorResult) -> Int)
        добавить("CoreFoundation.CFURLPathStyle.rawValue(CFURLPathStyle)", "Int", "{ $0.rawValue } as @Sendable (CFURLPathStyle) -> Int", { $0.rawValue } as @Sendable (CFURLPathStyle) -> Int)
        добавить("CoreFoundation.CFXMLEntityTypeCode.rawValue(CFXMLEntityTypeCode)", "Int", "{ $0.rawValue } as @Sendable (CFXMLEntityTypeCode) -> Int", { $0.rawValue } as @Sendable (CFXMLEntityTypeCode) -> Int)
        добавить("CoreFoundation.CFXMLNodeTypeCode.rawValue(CFXMLNodeTypeCode)", "Int", "{ $0.rawValue } as @Sendable (CFXMLNodeTypeCode) -> Int", { $0.rawValue } as @Sendable (CFXMLNodeTypeCode) -> Int)
        добавить("CoreFoundation.CFXMLParserOptions.rawValue(CFXMLParserOptions)", "UInt", "{ $0.rawValue } as @Sendable (CFXMLParserOptions) -> UInt", { $0.rawValue } as @Sendable (CFXMLParserOptions) -> UInt)
        добавить("CoreFoundation.CFXMLParserStatusCode.rawValue(CFXMLParserStatusCode)", "Int", "{ $0.rawValue } as @Sendable (CFXMLParserStatusCode) -> Int", { $0.rawValue } as @Sendable (CFXMLParserStatusCode) -> Int)
        добавить("CoreFoundation.CGRectEdge.rawValue(CGRectEdge)", "UInt32", "{ $0.rawValue } as @Sendable (CGRectEdge) -> UInt32", { $0.rawValue } as @Sendable (CGRectEdge) -> UInt32)
    }
}
#endif
