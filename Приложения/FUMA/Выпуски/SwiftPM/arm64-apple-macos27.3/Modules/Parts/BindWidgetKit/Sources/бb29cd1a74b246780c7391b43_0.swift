// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI
import WidgetKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb29cd1a74b246780c7391b43_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WidgetKit.EnvironmentValues.isActivityFullscreen(SwiftUI.EnvironmentValues)", "Bool", "{ $0.isActivityFullscreen } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool", { $0.isActivityFullscreen } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
