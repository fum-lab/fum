// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import WidgetKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe52a848e2b4f97c1ce751c6c_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("WidgetKit.AccessoryWidgetBackground.init()", "AccessoryWidgetBackground", "{ AccessoryWidgetBackground() } as @MainActor @Sendable () -> AccessoryWidgetBackground", { AccessoryWidgetBackground() } as @MainActor @Sendable () -> AccessoryWidgetBackground, главныйАктор: true)
        добавить("WidgetKit.NSUserActivityTypeLiveActivity() get", "String", "{ WidgetKit.NSUserActivityTypeLiveActivity } as @Sendable () -> String", { WidgetKit.NSUserActivityTypeLiveActivity } as @Sendable () -> String)
        добавить("WidgetKit.TimelineEntryRelevance.!=(TimelineEntryRelevance,TimelineEntryRelevance)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (TimelineEntryRelevance, TimelineEntryRelevance) -> Bool", { $0 != $1 } as @MainActor @Sendable (TimelineEntryRelevance, TimelineEntryRelevance) -> Bool, главныйАктор: true)
        добавить("WidgetKit.TimelineEntryRelevance.==(TimelineEntryRelevance,TimelineEntryRelevance)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (TimelineEntryRelevance, TimelineEntryRelevance) -> Bool", { $0 == $1 } as @MainActor @Sendable (TimelineEntryRelevance, TimelineEntryRelevance) -> Bool, главныйАктор: true)
        добавить("WidgetKit.TimelineEntryRelevance.hashValue(TimelineEntryRelevance)", "Int", "{ $0.hashValue } as @MainActor @Sendable (TimelineEntryRelevance) -> Int", { $0.hashValue } as @MainActor @Sendable (TimelineEntryRelevance) -> Int, главныйАктор: true)
        добавить("WidgetKit.TimelineEntryRelevance.score(TimelineEntryRelevance)", "Float", "{ $0.score } as @MainActor @Sendable (TimelineEntryRelevance) -> Float", { $0.score } as @MainActor @Sendable (TimelineEntryRelevance) -> Float, главныйАктор: true)
        добавить("WidgetKit.TimelineProviderContext.displaySize(TimelineProviderContext)", "CGSize", "{ $0.displaySize } as @MainActor @Sendable (TimelineProviderContext) -> CGSize", { $0.displaySize } as @MainActor @Sendable (TimelineProviderContext) -> CGSize, главныйАктор: true)
        добавить("WidgetKit.TimelineProviderContext.environmentVariants(TimelineProviderContext)", "TimelineProviderContext.EnvironmentVariants", "{ $0.environmentVariants } as @MainActor @Sendable (TimelineProviderContext) -> TimelineProviderContext.EnvironmentVariants", { $0.environmentVariants } as @MainActor @Sendable (TimelineProviderContext) -> TimelineProviderContext.EnvironmentVariants, главныйАктор: true)
        добавить("WidgetKit.TimelineProviderContext.family(TimelineProviderContext)", "WidgetFamily", "{ $0.family } as @MainActor @Sendable (TimelineProviderContext) -> WidgetFamily", { $0.family } as @MainActor @Sendable (TimelineProviderContext) -> WidgetFamily, главныйАктор: true)
        добавить("WidgetKit.TimelineProviderContext.isPreview(TimelineProviderContext)", "Bool", "{ $0.isPreview } as @MainActor @Sendable (TimelineProviderContext) -> Bool", { $0.isPreview } as @MainActor @Sendable (TimelineProviderContext) -> Bool, главныйАктор: true)
        добавить("WidgetKit.TimelineReloadPolicy.!=(TimelineReloadPolicy,TimelineReloadPolicy)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (TimelineReloadPolicy, TimelineReloadPolicy) -> Bool", { $0 != $1 } as @MainActor @Sendable (TimelineReloadPolicy, TimelineReloadPolicy) -> Bool, главныйАктор: true)
        добавить("WidgetKit.TimelineReloadPolicy.==(TimelineReloadPolicy,TimelineReloadPolicy)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (TimelineReloadPolicy, TimelineReloadPolicy) -> Bool", { $0 == $1 } as @MainActor @Sendable (TimelineReloadPolicy, TimelineReloadPolicy) -> Bool, главныйАктор: true)
        добавить("WidgetKit.TimelineReloadPolicy.after(Foundation.Date)", "TimelineReloadPolicy", "{ TimelineReloadPolicy.after($0) } as @MainActor @Sendable (Foundation.Date) -> TimelineReloadPolicy", { TimelineReloadPolicy.after($0) } as @MainActor @Sendable (Foundation.Date) -> TimelineReloadPolicy, главныйАктор: true)
        добавить("WidgetKit.TimelineReloadPolicy.atEnd()", "TimelineReloadPolicy", "{ TimelineReloadPolicy.atEnd } as @MainActor @Sendable () -> TimelineReloadPolicy", { TimelineReloadPolicy.atEnd } as @MainActor @Sendable () -> TimelineReloadPolicy, главныйАктор: true)
        добавить("WidgetKit.TimelineReloadPolicy.never()", "TimelineReloadPolicy", "{ TimelineReloadPolicy.never } as @MainActor @Sendable () -> TimelineReloadPolicy", { TimelineReloadPolicy.never } as @MainActor @Sendable () -> TimelineReloadPolicy, главныйАктор: true)
        добавить("WidgetKit.WidgetAccentedRenderingMode.!=(WidgetAccentedRenderingMode,WidgetAccentedRenderingMode)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (WidgetAccentedRenderingMode, WidgetAccentedRenderingMode) -> Bool", { $0 != $1 } as @MainActor @Sendable (WidgetAccentedRenderingMode, WidgetAccentedRenderingMode) -> Bool, главныйАктор: true)
        добавить("WidgetKit.WidgetAccentedRenderingMode.==(WidgetAccentedRenderingMode,WidgetAccentedRenderingMode)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (WidgetAccentedRenderingMode, WidgetAccentedRenderingMode) -> Bool", { $0 == $1 } as @MainActor @Sendable (WidgetAccentedRenderingMode, WidgetAccentedRenderingMode) -> Bool, главныйАктор: true)
        добавить("WidgetKit.WidgetAccentedRenderingMode.accented()", "WidgetAccentedRenderingMode", "{ WidgetAccentedRenderingMode.accented } as @MainActor @Sendable () -> WidgetAccentedRenderingMode", { WidgetAccentedRenderingMode.accented } as @MainActor @Sendable () -> WidgetAccentedRenderingMode, главныйАктор: true)
        добавить("WidgetKit.WidgetAccentedRenderingMode.accentedDesaturated()", "WidgetAccentedRenderingMode", "{ WidgetAccentedRenderingMode.accentedDesaturated } as @MainActor @Sendable () -> WidgetAccentedRenderingMode", { WidgetAccentedRenderingMode.accentedDesaturated } as @MainActor @Sendable () -> WidgetAccentedRenderingMode, главныйАктор: true)
        добавить("WidgetKit.WidgetAccentedRenderingMode.desaturated()", "WidgetAccentedRenderingMode", "{ WidgetAccentedRenderingMode.desaturated } as @MainActor @Sendable () -> WidgetAccentedRenderingMode", { WidgetAccentedRenderingMode.desaturated } as @MainActor @Sendable () -> WidgetAccentedRenderingMode, главныйАктор: true)
        добавить("WidgetKit.WidgetAccentedRenderingMode.fullColor()", "WidgetAccentedRenderingMode", "{ WidgetAccentedRenderingMode.fullColor } as @MainActor @Sendable () -> WidgetAccentedRenderingMode", { WidgetAccentedRenderingMode.fullColor } as @MainActor @Sendable () -> WidgetAccentedRenderingMode, главныйАктор: true)
        добавить("WidgetKit.WidgetAccentedRenderingMode.hashValue(WidgetAccentedRenderingMode)", "Int", "{ $0.hashValue } as @MainActor @Sendable (WidgetAccentedRenderingMode) -> Int", { $0.hashValue } as @MainActor @Sendable (WidgetAccentedRenderingMode) -> Int, главныйАктор: true)
        добавить("WidgetKit.WidgetCenter.UserInfoKey.activityID()", "String", "{ WidgetCenter.UserInfoKey.activityID } as @Sendable () -> String", { WidgetCenter.UserInfoKey.activityID } as @Sendable () -> String)
        добавить("WidgetKit.WidgetCenter.UserInfoKey.family()", "String", "{ WidgetCenter.UserInfoKey.family } as @Sendable () -> String", { WidgetCenter.UserInfoKey.family } as @Sendable () -> String)
        добавить("WidgetKit.WidgetCenter.UserInfoKey.kind()", "String", "{ WidgetCenter.UserInfoKey.kind } as @Sendable () -> String", { WidgetCenter.UserInfoKey.kind } as @Sendable () -> String)
        добавить("WidgetKit.WidgetCenter.invalidateConfigurationRecommendations(WidgetCenter)", "Void", "{ $0.invalidateConfigurationRecommendations() } as @MainActor @Sendable (WidgetCenter) -> Void", { $0.invalidateConfigurationRecommendations() } as @MainActor @Sendable (WidgetCenter) -> Void, главныйАктор: true)
        добавить("WidgetKit.WidgetCenter.invalidateRelevance(WidgetCenter,String)", "Void", "{ $0.invalidateRelevance(ofKind: $1) } as @MainActor @Sendable (WidgetCenter, String) -> Void", { $0.invalidateRelevance(ofKind: $1) } as @MainActor @Sendable (WidgetCenter, String) -> Void, главныйАктор: true)
        добавить("WidgetKit.WidgetCenter.reloadAllTimelines(WidgetCenter)", "Void", "{ $0.reloadAllTimelines() } as @MainActor @Sendable (WidgetCenter) -> Void", { $0.reloadAllTimelines() } as @MainActor @Sendable (WidgetCenter) -> Void, главныйАктор: true)
        добавить("WidgetKit.WidgetCenter.reloadTimelines(WidgetCenter,String)", "Void", "{ $0.reloadTimelines(ofKind: $1) } as @MainActor @Sendable (WidgetCenter, String) -> Void", { $0.reloadTimelines(ofKind: $1) } as @MainActor @Sendable (WidgetCenter, String) -> Void, главныйАктор: true)
        добавить("WidgetKit.WidgetCenter.shared()", "WidgetCenter", "{ WidgetCenter.shared } as @MainActor @Sendable () -> WidgetCenter", { WidgetCenter.shared } as @MainActor @Sendable () -> WidgetCenter, главныйАктор: true)
        добавить("WidgetKit.WidgetFamily.!=(WidgetFamily,WidgetFamily)", "Bool", "{ $0 != $1 } as @Sendable (WidgetFamily, WidgetFamily) -> Bool", { $0 != $1 } as @Sendable (WidgetFamily, WidgetFamily) -> Bool)
        добавить("WidgetKit.WidgetFamily.debugDescription(WidgetFamily)", "String", "{ $0.debugDescription } as @Sendable (WidgetFamily) -> String", { $0.debugDescription } as @Sendable (WidgetFamily) -> String)
        добавить("WidgetKit.WidgetFamily.description(WidgetFamily)", "String", "{ $0.description } as @Sendable (WidgetFamily) -> String", { $0.description } as @Sendable (WidgetFamily) -> String)
        добавить("WidgetKit.WidgetFamily.hashValue(WidgetFamily)", "Int", "{ $0.hashValue } as @Sendable (WidgetFamily) -> Int", { $0.hashValue } as @Sendable (WidgetFamily) -> Int)
        добавить("WidgetKit.WidgetFamily.init(rawValue:Int)", "WidgetFamily?", "{ WidgetFamily(rawValue: $0) } as @Sendable (Int) -> WidgetFamily?", { WidgetFamily(rawValue: $0) } as @Sendable (Int) -> WidgetFamily?)
        добавить("WidgetKit.WidgetFamily.rawValue(WidgetFamily)", "Int", "{ $0.rawValue } as @Sendable (WidgetFamily) -> Int", { $0.rawValue } as @Sendable (WidgetFamily) -> Int)
        добавить("WidgetKit.WidgetFamily.systemExtraLarge()", "WidgetFamily", "{ WidgetFamily.systemExtraLarge } as @Sendable () -> WidgetFamily", { WidgetFamily.systemExtraLarge } as @Sendable () -> WidgetFamily)
        добавить("WidgetKit.WidgetFamily.systemExtraLargePortrait()", "WidgetFamily", "{ WidgetFamily.systemExtraLargePortrait } as @Sendable () -> WidgetFamily", { WidgetFamily.systemExtraLargePortrait } as @Sendable () -> WidgetFamily)
        добавить("WidgetKit.WidgetFamily.systemLarge()", "WidgetFamily", "{ WidgetFamily.systemLarge } as @Sendable () -> WidgetFamily", { WidgetFamily.systemLarge } as @Sendable () -> WidgetFamily)
        добавить("WidgetKit.WidgetFamily.systemMedium()", "WidgetFamily", "{ WidgetFamily.systemMedium } as @Sendable () -> WidgetFamily", { WidgetFamily.systemMedium } as @Sendable () -> WidgetFamily)
        добавить("WidgetKit.WidgetFamily.systemSmall()", "WidgetFamily", "{ WidgetFamily.systemSmall } as @Sendable () -> WidgetFamily", { WidgetFamily.systemSmall } as @Sendable () -> WidgetFamily)
        добавить("WidgetKit.WidgetInfo.!=(WidgetInfo,WidgetInfo)", "Bool", "{ $0 != $1 } as @Sendable (WidgetInfo, WidgetInfo) -> Bool", { $0 != $1 } as @Sendable (WidgetInfo, WidgetInfo) -> Bool)
        добавить("WidgetKit.WidgetInfo.==(WidgetInfo,WidgetInfo)", "Bool", "{ $0 == $1 } as @Sendable (WidgetInfo, WidgetInfo) -> Bool", { $0 == $1 } as @Sendable (WidgetInfo, WidgetInfo) -> Bool)
        добавить("WidgetKit.WidgetInfo.debugDescription(WidgetInfo)", "String", "{ $0.debugDescription } as @Sendable (WidgetInfo) -> String", { $0.debugDescription } as @Sendable (WidgetInfo) -> String)
        добавить("WidgetKit.WidgetInfo.family(WidgetInfo)", "WidgetFamily", "{ $0.family } as @Sendable (WidgetInfo) -> WidgetFamily", { $0.family } as @Sendable (WidgetInfo) -> WidgetFamily)
        добавить("WidgetKit.WidgetInfo.hashValue(WidgetInfo)", "Int", "{ $0.hashValue } as @Sendable (WidgetInfo) -> Int", { $0.hashValue } as @Sendable (WidgetInfo) -> Int)
        добавить("WidgetKit.WidgetInfo.id(WidgetInfo)", "WidgetInfo", "{ $0.id } as @Sendable (WidgetInfo) -> WidgetInfo", { $0.id } as @Sendable (WidgetInfo) -> WidgetInfo)
        добавить("WidgetKit.WidgetInfo.kind(WidgetInfo)", "String", "{ $0.kind } as @Sendable (WidgetInfo) -> String", { $0.kind } as @Sendable (WidgetInfo) -> String)
    }

    private mutating func часть48() {
        добавить("WidgetKit.WidgetPreviewContext.init(family:WidgetFamily)", "WidgetPreviewContext", "{ WidgetPreviewContext(family: $0) } as @MainActor @Sendable (WidgetFamily) -> WidgetPreviewContext", { WidgetPreviewContext(family: $0) } as @MainActor @Sendable (WidgetFamily) -> WidgetPreviewContext, главныйАктор: true)
        добавить("WidgetKit.WidgetPushInfo.token(WidgetPushInfo)", "Foundation.Data", "{ $0.token } as @Sendable (WidgetPushInfo) -> Foundation.Data", { $0.token } as @Sendable (WidgetPushInfo) -> Foundation.Data)
        добавить("WidgetKit.WidgetRelevanceGroup.automatic()", "WidgetRelevanceGroup", "{ WidgetRelevanceGroup.automatic } as @MainActor @Sendable () -> WidgetRelevanceGroup", { WidgetRelevanceGroup.automatic } as @MainActor @Sendable () -> WidgetRelevanceGroup, главныйАктор: true)
        добавить("WidgetKit.WidgetRelevanceGroup.named(String)", "WidgetRelevanceGroup", "{ WidgetRelevanceGroup.named($0) } as @MainActor @Sendable (String) -> WidgetRelevanceGroup", { WidgetRelevanceGroup.named($0) } as @MainActor @Sendable (String) -> WidgetRelevanceGroup, главныйАктор: true)
        добавить("WidgetKit.WidgetRelevanceGroup.ungrouped()", "WidgetRelevanceGroup", "{ WidgetRelevanceGroup.ungrouped } as @MainActor @Sendable () -> WidgetRelevanceGroup", { WidgetRelevanceGroup.ungrouped } as @MainActor @Sendable () -> WidgetRelevanceGroup, главныйАктор: true)
        добавить("WidgetKit.WidgetRenderingMode.!=(WidgetRenderingMode,WidgetRenderingMode)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (WidgetRenderingMode, WidgetRenderingMode) -> Bool", { $0 != $1 } as @MainActor @Sendable (WidgetRenderingMode, WidgetRenderingMode) -> Bool, главныйАктор: true)
        добавить("WidgetKit.WidgetRenderingMode.==(WidgetRenderingMode,WidgetRenderingMode)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (WidgetRenderingMode, WidgetRenderingMode) -> Bool", { $0 == $1 } as @MainActor @Sendable (WidgetRenderingMode, WidgetRenderingMode) -> Bool, главныйАктор: true)
        добавить("WidgetKit.WidgetRenderingMode.accented()", "WidgetRenderingMode", "{ WidgetRenderingMode.accented } as @MainActor @Sendable () -> WidgetRenderingMode", { WidgetRenderingMode.accented } as @MainActor @Sendable () -> WidgetRenderingMode, главныйАктор: true)
        добавить("WidgetKit.WidgetRenderingMode.description(WidgetRenderingMode)", "String", "{ $0.description } as @MainActor @Sendable (WidgetRenderingMode) -> String", { $0.description } as @MainActor @Sendable (WidgetRenderingMode) -> String, главныйАктор: true)
        добавить("WidgetKit.WidgetRenderingMode.fullColor()", "WidgetRenderingMode", "{ WidgetRenderingMode.fullColor } as @MainActor @Sendable () -> WidgetRenderingMode", { WidgetRenderingMode.fullColor } as @MainActor @Sendable () -> WidgetRenderingMode, главныйАктор: true)
        добавить("WidgetKit.WidgetRenderingMode.vibrant()", "WidgetRenderingMode", "{ WidgetRenderingMode.vibrant } as @MainActor @Sendable () -> WidgetRenderingMode", { WidgetRenderingMode.vibrant } as @MainActor @Sendable () -> WidgetRenderingMode, главныйАктор: true)
    }
}
#endif
