// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import Foundation

@MainActor func примерCoreFoundation(_ значения: inout [String: String]) {
    let _: Int.Type = CFIndex.self
    let _: UInt.Type = CFOptionFlags.self
    let _: UInt32.Type = CFStringEncoding.self
    значения["CoreFoundation.CFCalendarUnit.init(rawValue:CFOptionFlags)"] = String(CFCalendarUnit.day.rawValue as UInt)
    значения["CoreFoundation.CFCharacterSetPredefinedSet.init(rawValue:CFIndex)"] = String(CFCharacterSetPredefinedSet.alphaNumeric.rawValue as Int)
    значения["CoreFoundation.CFComparisonResult.init(rawValue:CFIndex)"] = String(CFComparisonResult.compareEqualTo.rawValue as Int)
    значения["CoreFoundation.CFDataSearchFlags.init(rawValue:CFOptionFlags)"] = String(CFDataSearchFlags.anchored.rawValue as UInt)
    значения["CoreFoundation.CFDateFormatterStyle.init(rawValue:CFIndex)"] = String(CFDateFormatterStyle.fullStyle.rawValue as Int)
    значения["CoreFoundation.CFFileSecurityClearOptions.init(rawValue:CFOptionFlags)"] = String(CFFileSecurityClearOptions.accessControlList.rawValue as UInt)
    значения["CoreFoundation.CFGregorianUnitFlags.init(rawValue:CFOptionFlags)"] = подобрать { (n: UInt) -> UInt? in CFGregorianUnitFlags(rawValue: n).rawValue }
    значения["CoreFoundation.CFISO8601DateFormatOptions.init(rawValue:CFOptionFlags)"] = String(CFISO8601DateFormatOptions.withColonSeparatorInTime.rawValue as UInt)
    значения["CoreFoundation.CFLocaleLanguageDirection.init(rawValue:CFIndex)"] = String(CFLocaleLanguageDirection.bottomToTop.rawValue as Int)
    значения["CoreFoundation.CFNotificationSuspensionBehavior.init(rawValue:CFIndex)"] = String(CFNotificationSuspensionBehavior.coalesce.rawValue as Int)
    значения["CoreFoundation.CFNumberFormatterOptionFlags.init(rawValue:CFOptionFlags)"] = String(CFNumberFormatterOptionFlags.parseIntegersOnly.rawValue as UInt)
    значения["CoreFoundation.CFNumberFormatterPadPosition.init(rawValue:CFIndex)"] = String(CFNumberFormatterPadPosition.afterPrefix.rawValue as Int)
    значения["CoreFoundation.CFNumberFormatterRoundingMode.init(rawValue:CFIndex)"] = String(CFNumberFormatterRoundingMode.roundCeiling.rawValue as Int)
    значения["CoreFoundation.CFNumberFormatterStyle.init(rawValue:CFIndex)"] = String(CFNumberFormatterStyle.currencyAccountingStyle.rawValue as Int)
    значения["CoreFoundation.CFNumberType.init(rawValue:CFIndex)"] = String(CFNumberType.cfIndexType.rawValue as Int)
    значения["CoreFoundation.CFPropertyListFormat.init(rawValue:CFIndex)"] = String(CFPropertyListFormat.binaryFormat_v1_0.rawValue as Int)
    значения["CoreFoundation.CFPropertyListMutabilityOptions.init(rawValue:CFOptionFlags)"] = String(CFPropertyListMutabilityOptions.mutableContainers.rawValue as UInt)
    значения["CoreFoundation.CFRunLoopActivity.init(rawValue:CFOptionFlags)"] = String(CFRunLoopActivity.afterWaiting.rawValue as UInt)
    значения["CoreFoundation.CFRunLoopRunResult.init(rawValue:Int32)"] = String(CFRunLoopRunResult.finished.rawValue as Int32)
    значения["CoreFoundation.CFSocketCallBackType.init(rawValue:CFOptionFlags)"] = String(CFSocketCallBackType.acceptCallBack.rawValue as UInt)
    значения["CoreFoundation.CFSocketError.init(rawValue:CFIndex)"] = String(CFSocketError.error.rawValue as Int)
    значения["CoreFoundation.CFStreamErrorDomain.init(rawValue:CFIndex)"] = String(CFStreamErrorDomain.POSIX.rawValue as Int)
    значения["CoreFoundation.CFStreamEventType.init(rawValue:CFOptionFlags)"] = String(CFStreamEventType.canAcceptBytes.rawValue as UInt)
    значения["CoreFoundation.CFStreamStatus.init(rawValue:CFIndex)"] = String(CFStreamStatus.atEnd.rawValue as Int)
    значения["CoreFoundation.CFStringBuiltInEncodings.init(rawValue:CFStringEncoding)"] = String(CFStringBuiltInEncodings.ASCII.rawValue as UInt32)
    значения["CoreFoundation.CFStringCompareFlags.init(rawValue:CFOptionFlags)"] = String(CFStringCompareFlags.compareAnchored.rawValue as UInt)
    значения["CoreFoundation.CFStringEncodings.init(rawValue:CFIndex)"] = String(CFStringEncodings.ANSEL.rawValue as Int)
    значения["CoreFoundation.CFStringNormalizationForm.init(rawValue:CFIndex)"] = String(CFStringNormalizationForm.C.rawValue as Int)
    значения["CoreFoundation.CFStringTokenizerTokenType.init(rawValue:CFOptionFlags)"] = String(CFStringTokenizerTokenType.hasDerivedSubTokensMask.rawValue as UInt)
    значения["CoreFoundation.CFTimeZoneNameStyle.init(rawValue:CFIndex)"] = String(CFTimeZoneNameStyle.daylightSaving.rawValue as Int)
    значения["CoreFoundation.CFURLBookmarkCreationOptions.init(rawValue:CFOptionFlags)"] = String(CFURLBookmarkCreationOptions.minimalBookmarkMask.rawValue as UInt)
    значения["CoreFoundation.CFURLBookmarkResolutionOptions.init(rawValue:CFOptionFlags)"] = String(CFURLBookmarkResolutionOptions.cfBookmarkResolutionWithoutMountingMask.rawValue as UInt)
    значения["CoreFoundation.CFURLComponentType.init(rawValue:CFIndex)"] = String(CFURLComponentType.fragment.rawValue as Int)
    значения["CoreFoundation.CFURLEnumeratorOptions.init(rawValue:CFOptionFlags)"] = String(CFURLEnumeratorOptions.descendRecursively.rawValue as UInt)
    значения["CoreFoundation.CFURLEnumeratorResult.init(rawValue:CFIndex)"] = String(CFURLEnumeratorResult.directoryPostOrderSuccess.rawValue as Int)
    значения["CoreFoundation.CFURLPathStyle.init(rawValue:CFIndex)"] = String(CFURLPathStyle.cfurlWindowsPathStyle.rawValue as Int)
    значения["CoreFoundation.CFXMLEntityTypeCode.init(rawValue:CFIndex)"] = String(CFXMLEntityTypeCode.character.rawValue as Int)
    значения["CoreFoundation.CFXMLNodeTypeCode.init(rawValue:CFIndex)"] = String(CFXMLNodeTypeCode.attribute.rawValue as Int)
    значения["CoreFoundation.CFXMLParserOptions.init(rawValue:CFOptionFlags)"] = String(CFXMLParserOptions.addImpliedAttributes.rawValue as UInt)
    значения["CoreFoundation.CFXMLParserStatusCode.init(rawValue:CFIndex)"] = String(CFXMLParserStatusCode.errorElementlessDocument.rawValue as Int)
    значения["CoreFoundation.CGRectEdge.init(rawValue:UInt32)"] = String(CGRectEdge.maxXEdge.rawValue as UInt32)
}
