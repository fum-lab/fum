// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Accessibility
import Foundation

@MainActor func примерAccessibility(_ числа: inout [String: String]) {
    числа["Accessibility.AXChartDescriptor.ContentDirection.init(rawValue:Int)"] = String(AXChartDescriptor.ContentDirection.bottomToTop.rawValue as Int)
    числа["Accessibility.AXCustomContent.Importance.init(rawValue:UInt)"] = String(AXCustomContent.Importance.high.rawValue as UInt)
    числа["Accessibility.AXNumericDataAxisDescriptor.ScaleType.init(rawValue:Int)"] = String(AXNumericDataAxisDescriptor.ScaleType.linear.rawValue as Int)
    числа["Accessibility.AccessibilitySettings.Feature.init(rawValue:Int)"] = String(AccessibilitySettings.Feature.allowAppsToAddAudioToCalls.rawValue as Int)
    числа["Accessibility.AttributeScopes.AccessibilityAttributes.HeadingLevelAttribute.HeadingLevel.init(rawValue:Int)"] = String(AttributeScopes.AccessibilityAttributes.HeadingLevelAttribute.HeadingLevel.h1.rawValue as Int)
}
