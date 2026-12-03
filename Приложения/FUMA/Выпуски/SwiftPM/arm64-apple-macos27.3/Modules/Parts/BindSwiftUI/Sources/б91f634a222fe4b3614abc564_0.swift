// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б91f634a222fe4b3614abc564_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUI.EmptyControlWidgetConfiguration.init()", "EmptyControlWidgetConfiguration", "{ EmptyControlWidgetConfiguration() } as @MainActor @Sendable () -> EmptyControlWidgetConfiguration", { EmptyControlWidgetConfiguration() } as @MainActor @Sendable () -> EmptyControlWidgetConfiguration, главныйАктор: true)
        добавить("SwiftUI.EmptyControlWidgetTemplate.init()", "EmptyControlWidgetTemplate", "{ EmptyControlWidgetTemplate() } as @MainActor @Sendable () -> EmptyControlWidgetTemplate", { EmptyControlWidgetTemplate() } as @MainActor @Sendable () -> EmptyControlWidgetTemplate, главныйАктор: true)
        добавить("SwiftUI.SpacerSizing.fixed()", "SpacerSizing", "{ SpacerSizing.fixed } as @Sendable () -> SpacerSizing", { SpacerSizing.fixed } as @Sendable () -> SpacerSizing)
        добавить("SwiftUI.SpacerSizing.flexible()", "SpacerSizing", "{ SpacerSizing.flexible } as @Sendable () -> SpacerSizing", { SpacerSizing.flexible } as @Sendable () -> SpacerSizing)
        добавить("SwiftUI.TabSearchActivation.searchTabSelection()", "TabSearchActivation", "{ TabSearchActivation.searchTabSelection } as @Sendable () -> TabSearchActivation", { TabSearchActivation.searchTabSelection } as @Sendable () -> TabSearchActivation)
        добавить("SwiftUI.ToolbarItemPlacement.keyboard()", "ToolbarItemPlacement", "{ ToolbarItemPlacement.keyboard } as @MainActor @Sendable () -> ToolbarItemPlacement", { ToolbarItemPlacement.keyboard } as @MainActor @Sendable () -> ToolbarItemPlacement, главныйАктор: true)
        добавить("SwiftUI.ToolbarItemVisibilityPriority.high()", "ToolbarItemVisibilityPriority", "{ ToolbarItemVisibilityPriority.high } as @Sendable () -> ToolbarItemVisibilityPriority", { ToolbarItemVisibilityPriority.high } as @Sendable () -> ToolbarItemVisibilityPriority)
        добавить("SwiftUI.ToolbarItemVisibilityPriority.init(higherThan:ToolbarItemVisibilityPriority)", "ToolbarItemVisibilityPriority", "{ ToolbarItemVisibilityPriority(higherThan: $0) } as @Sendable (ToolbarItemVisibilityPriority) -> ToolbarItemVisibilityPriority", { ToolbarItemVisibilityPriority(higherThan: $0) } as @Sendable (ToolbarItemVisibilityPriority) -> ToolbarItemVisibilityPriority)
        добавить("SwiftUI.ToolbarItemVisibilityPriority.init(lowerThan:ToolbarItemVisibilityPriority)", "ToolbarItemVisibilityPriority", "{ ToolbarItemVisibilityPriority(lowerThan: $0) } as @Sendable (ToolbarItemVisibilityPriority) -> ToolbarItemVisibilityPriority", { ToolbarItemVisibilityPriority(lowerThan: $0) } as @Sendable (ToolbarItemVisibilityPriority) -> ToolbarItemVisibilityPriority)
        добавить("SwiftUI.ToolbarItemVisibilityPriority.low()", "ToolbarItemVisibilityPriority", "{ ToolbarItemVisibilityPriority.low } as @Sendable () -> ToolbarItemVisibilityPriority", { ToolbarItemVisibilityPriority.low } as @Sendable () -> ToolbarItemVisibilityPriority)
        добавить("SwiftUI.ToolbarSpacer.init(SpacerSizing,placement:ToolbarItemPlacement)", "ToolbarSpacer", "{ ToolbarSpacer($0, placement: $1) } as @MainActor @Sendable (SpacerSizing, ToolbarItemPlacement) -> ToolbarSpacer", { ToolbarSpacer($0, placement: $1) } as @MainActor @Sendable (SpacerSizing, ToolbarItemPlacement) -> ToolbarSpacer, главныйАктор: true)
    }
}
#endif
