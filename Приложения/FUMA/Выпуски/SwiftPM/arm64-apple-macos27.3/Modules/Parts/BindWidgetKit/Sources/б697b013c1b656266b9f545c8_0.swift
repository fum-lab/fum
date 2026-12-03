// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI
import WidgetKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б697b013c1b656266b9f545c8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.ContainerBackgroundPlacement.widget()", "SwiftUI.ContainerBackgroundPlacement", "{ SwiftUI.ContainerBackgroundPlacement.widget } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement", { SwiftUI.ContainerBackgroundPlacement.widget } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement, зависимости: ["SwiftUI"])
        добавить("WidgetKit.EnvironmentValues.showsWidgetContainerBackground(SwiftUI.EnvironmentValues)", "Bool", "{ $0.showsWidgetContainerBackground } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool", { $0.showsWidgetContainerBackground } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("WidgetKit.EnvironmentValues.widgetContentMargins(SwiftUI.EnvironmentValues)", "SwiftUI.EdgeInsets", "{ $0.widgetContentMargins } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> SwiftUI.EdgeInsets", { $0.widgetContentMargins } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> SwiftUI.EdgeInsets, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
