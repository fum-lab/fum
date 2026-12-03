// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import Foundation

@MainActor func примерCoreFoundation(_ числа: inout [String: String]) {
    let _: Int.Type = CFIndex.self
    let _: UInt.Type = CFOptionFlags.self
    let _: UInt32.Type = CFStringEncoding.self
    числа["CoreFoundation.CFCalendarUnit.init(rawValue:CFOptionFlags)"] = String(CFCalendarUnit.day.rawValue as UInt)
    числа["CoreFoundation.CFCharacterSetPredefinedSet.init(rawValue:CFIndex)"] = String(CFCharacterSetPredefinedSet.alphaNumeric.rawValue as Int)
    числа["CoreFoundation.CFComparisonResult.init(rawValue:CFIndex)"] = String(CFComparisonResult.compareEqualTo.rawValue as Int)
    числа["CoreFoundation.CFDataSearchFlags.init(rawValue:CFOptionFlags)"] = String(CFDataSearchFlags.anchored.rawValue as UInt)
    числа["CoreFoundation.CFDateFormatterStyle.init(rawValue:CFIndex)"] = String(CFDateFormatterStyle.fullStyle.rawValue as Int)
    числа["CoreFoundation.CFFileSecurityClearOptions.init(rawValue:CFOptionFlags)"] = String(CFFileSecurityClearOptions.accessControlList.rawValue as UInt)
    числа["CoreFoundation.CFGregorianUnitFlags.init(rawValue:CFOptionFlags)"] = подобрать { (n: UInt) -> UInt? in CFGregorianUnitFlags(rawValue: n).rawValue }
    числа["CoreFoundation.CFISO8601DateFormatOptions.init(rawValue:CFOptionFlags)"] = String(CFISO8601DateFormatOptions.withColonSeparatorInTime.rawValue as UInt)
    числа["CoreFoundation.CFLocaleLanguageDirection.init(rawValue:CFIndex)"] = String(CFLocaleLanguageDirection.bottomToTop.rawValue as Int)
    числа["CoreFoundation.CFNotificationSuspensionBehavior.init(rawValue:CFIndex)"] = String(CFNotificationSuspensionBehavior.coalesce.rawValue as Int)
    числа["CoreFoundation.CFNumberFormatterOptionFlags.init(rawValue:CFOptionFlags)"] = String(CFNumberFormatterOptionFlags.parseIntegersOnly.rawValue as UInt)
    числа["CoreFoundation.CFNumberFormatterPadPosition.init(rawValue:CFIndex)"] = String(CFNumberFormatterPadPosition.afterPrefix.rawValue as Int)
    числа["CoreFoundation.CFNumberFormatterRoundingMode.init(rawValue:CFIndex)"] = String(CFNumberFormatterRoundingMode.roundCeiling.rawValue as Int)
    числа["CoreFoundation.CFNumberFormatterStyle.init(rawValue:CFIndex)"] = String(CFNumberFormatterStyle.currencyAccountingStyle.rawValue as Int)
    числа["CoreFoundation.CFNumberType.init(rawValue:CFIndex)"] = String(CFNumberType.cfIndexType.rawValue as Int)
    числа["CoreFoundation.CFPropertyListFormat.init(rawValue:CFIndex)"] = String(CFPropertyListFormat.binaryFormat_v1_0.rawValue as Int)
    числа["CoreFoundation.CFPropertyListMutabilityOptions.init(rawValue:CFOptionFlags)"] = String(CFPropertyListMutabilityOptions.mutableContainers.rawValue as UInt)
    числа["CoreFoundation.CFRunLoopActivity.init(rawValue:CFOptionFlags)"] = String(CFRunLoopActivity.afterWaiting.rawValue as UInt)
    числа["CoreFoundation.CFRunLoopRunResult.init(rawValue:Int32)"] = String(CFRunLoopRunResult.finished.rawValue as Int32)
    числа["CoreFoundation.CFSocketCallBackType.init(rawValue:CFOptionFlags)"] = String(CFSocketCallBackType.acceptCallBack.rawValue as UInt)
    числа["CoreFoundation.CFSocketError.init(rawValue:CFIndex)"] = String(CFSocketError.error.rawValue as Int)
    числа["CoreFoundation.CFStreamErrorDomain.init(rawValue:CFIndex)"] = String(CFStreamErrorDomain.POSIX.rawValue as Int)
    числа["CoreFoundation.CFStreamEventType.init(rawValue:CFOptionFlags)"] = String(CFStreamEventType.canAcceptBytes.rawValue as UInt)
    числа["CoreFoundation.CFStreamStatus.init(rawValue:CFIndex)"] = String(CFStreamStatus.atEnd.rawValue as Int)
    числа["CoreFoundation.CFStringBuiltInEncodings.init(rawValue:CFStringEncoding)"] = String(CFStringBuiltInEncodings.ASCII.rawValue as UInt32)
    числа["CoreFoundation.CFStringCompareFlags.init(rawValue:CFOptionFlags)"] = String(CFStringCompareFlags.compareAnchored.rawValue as UInt)
    числа["CoreFoundation.CFStringEncodings.init(rawValue:CFIndex)"] = String(CFStringEncodings.ANSEL.rawValue as Int)
    числа["CoreFoundation.CFStringNormalizationForm.init(rawValue:CFIndex)"] = String(CFStringNormalizationForm.C.rawValue as Int)
    числа["CoreFoundation.CFStringTokenizerTokenType.init(rawValue:CFOptionFlags)"] = String(CFStringTokenizerTokenType.hasDerivedSubTokensMask.rawValue as UInt)
    числа["CoreFoundation.CFTimeZoneNameStyle.init(rawValue:CFIndex)"] = String(CFTimeZoneNameStyle.daylightSaving.rawValue as Int)
    числа["CoreFoundation.CFURLBookmarkCreationOptions.init(rawValue:CFOptionFlags)"] = String(CFURLBookmarkCreationOptions.minimalBookmarkMask.rawValue as UInt)
    числа["CoreFoundation.CFURLBookmarkResolutionOptions.init(rawValue:CFOptionFlags)"] = String(CFURLBookmarkResolutionOptions.cfBookmarkResolutionWithoutMountingMask.rawValue as UInt)
    числа["CoreFoundation.CFURLComponentType.init(rawValue:CFIndex)"] = String(CFURLComponentType.fragment.rawValue as Int)
    числа["CoreFoundation.CFURLEnumeratorOptions.init(rawValue:CFOptionFlags)"] = String(CFURLEnumeratorOptions.descendRecursively.rawValue as UInt)
    числа["CoreFoundation.CFURLEnumeratorResult.init(rawValue:CFIndex)"] = String(CFURLEnumeratorResult.directoryPostOrderSuccess.rawValue as Int)
    числа["CoreFoundation.CFURLPathStyle.init(rawValue:CFIndex)"] = String(CFURLPathStyle.cfurlWindowsPathStyle.rawValue as Int)
    числа["CoreFoundation.CFXMLEntityTypeCode.init(rawValue:CFIndex)"] = String(CFXMLEntityTypeCode.character.rawValue as Int)
    числа["CoreFoundation.CFXMLNodeTypeCode.init(rawValue:CFIndex)"] = String(CFXMLNodeTypeCode.attribute.rawValue as Int)
    числа["CoreFoundation.CFXMLParserOptions.init(rawValue:CFOptionFlags)"] = String(CFXMLParserOptions.addImpliedAttributes.rawValue as UInt)
    числа["CoreFoundation.CFXMLParserStatusCode.init(rawValue:CFIndex)"] = String(CFXMLParserStatusCode.errorElementlessDocument.rawValue as Int)
    числа["CoreFoundation.CGRectEdge.init(rawValue:UInt32)"] = String(CGRectEdge.maxXEdge.rawValue as UInt32)
}
