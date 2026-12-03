// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI
import WidgetKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3ec51d53cf4d3cdffbff2d0b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.DynamicIsland.keylineTint(DynamicIsland,SwiftUI.Color?)", "DynamicIsland", "{ $0.keylineTint($1) } as @MainActor @Sendable (DynamicIsland, SwiftUI.Color?) -> DynamicIsland", { $0.keylineTint($1) } as @MainActor @Sendable (DynamicIsland, SwiftUI.Color?) -> DynamicIsland, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("WidgetKit.EnvironmentValues.isActivityUpdateReduced(SwiftUI.EnvironmentValues)", "Bool", "{ $0.isActivityUpdateReduced } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool", { $0.isActivityUpdateReduced } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавитьИзменение("WidgetKit.EnvironmentValues.isActivityUpdateReduced(SwiftUI.EnvironmentValues,Bool) set", "Void", "{ $0.isActivityUpdateReduced = $1 } as @MainActor @Sendable (inout SwiftUI.EnvironmentValues, Bool) -> Void", { $0.isActivityUpdateReduced = $1 } as @MainActor @Sendable (inout SwiftUI.EnvironmentValues, Bool) -> Void, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("WidgetKit.EnvironmentValues.isDynamicIslandLimitedInWidth(SwiftUI.EnvironmentValues)", "Bool", "{ $0.isDynamicIslandLimitedInWidth } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool", { $0.isDynamicIslandLimitedInWidth } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
