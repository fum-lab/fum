// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI
import WidgetKit

extension КаталогAPI {
    mutating func модуль614() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.ContainerBackgroundPlacement.widget()", "SwiftUI.ContainerBackgroundPlacement", "{ SwiftUI.ContainerBackgroundPlacement.widget } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement", { SwiftUI.ContainerBackgroundPlacement.widget } as @Sendable () -> SwiftUI.ContainerBackgroundPlacement, зависимости: ["SwiftUI"])
        добавить("WidgetKit.EnvironmentValues.showsWidgetContainerBackground(SwiftUI.EnvironmentValues)", "Bool", "{ $0.showsWidgetContainerBackground } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool", { $0.showsWidgetContainerBackground } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("WidgetKit.EnvironmentValues.showsWidgetLabel(SwiftUI.EnvironmentValues)", "Bool", "{ $0.showsWidgetLabel } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool", { $0.showsWidgetLabel } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавитьИзменение("WidgetKit.EnvironmentValues.showsWidgetLabel(SwiftUI.EnvironmentValues,Bool) set", "Void", "{ $0.showsWidgetLabel = $1 } as @MainActor @Sendable (inout SwiftUI.EnvironmentValues, Bool) -> Void", { $0.showsWidgetLabel = $1 } as @MainActor @Sendable (inout SwiftUI.EnvironmentValues, Bool) -> Void, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("WidgetKit.EnvironmentValues.widgetContentMargins(SwiftUI.EnvironmentValues)", "SwiftUI.EdgeInsets", "{ $0.widgetContentMargins } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> SwiftUI.EdgeInsets", { $0.widgetContentMargins } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> SwiftUI.EdgeInsets, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
