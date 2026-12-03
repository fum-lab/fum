// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe7bfdbbc5e7b18d2162ae602_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUICore.AccessibilityActionKind.delete()", "AccessibilityActionKind", "{ AccessibilityActionKind.delete } as @Sendable () -> AccessibilityActionKind", { AccessibilityActionKind.delete } as @Sendable () -> AccessibilityActionKind, импорт: "SwiftUI")
        добавить("SwiftUICore.AccessibilityActionKind.showMenu()", "AccessibilityActionKind", "{ AccessibilityActionKind.showMenu } as @Sendable () -> AccessibilityActionKind", { AccessibilityActionKind.showMenu } as @Sendable () -> AccessibilityActionKind, импорт: "SwiftUI")
        добавить("SwiftUICore.ContentShapeKinds.focusEffect()", "ContentShapeKinds", "{ ContentShapeKinds.focusEffect } as @Sendable () -> ContentShapeKinds", { ContentShapeKinds.focusEffect } as @Sendable () -> ContentShapeKinds, импорт: "SwiftUI")
        добавить("SwiftUICore.MaterialActiveAppearance.inactive()", "MaterialActiveAppearance", "{ MaterialActiveAppearance.inactive } as @Sendable () -> MaterialActiveAppearance", { MaterialActiveAppearance.inactive } as @Sendable () -> MaterialActiveAppearance, импорт: "SwiftUI")
    }
}
#endif
