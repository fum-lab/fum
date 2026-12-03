// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бcc984d2cc53e6edb1a078352_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUICore.ContentShapeKinds.dragPreview()", "ContentShapeKinds", "{ ContentShapeKinds.dragPreview } as @Sendable () -> ContentShapeKinds", { ContentShapeKinds.dragPreview } as @Sendable () -> ContentShapeKinds, импорт: "SwiftUI")
        добавить("SwiftUICore.DisabledTextSelectability.allowsSelection()", "Bool", "{ DisabledTextSelectability.allowsSelection } as @Sendable () -> Bool", { DisabledTextSelectability.allowsSelection } as @Sendable () -> Bool, импорт: "SwiftUI")
        добавить("SwiftUICore.DisabledTextSelectability.disabled()", "DisabledTextSelectability", "{ DisabledTextSelectability.disabled } as @MainActor @Sendable () -> DisabledTextSelectability", { DisabledTextSelectability.disabled } as @MainActor @Sendable () -> DisabledTextSelectability, импорт: "SwiftUI", главныйАктор: true)
        добавить("SwiftUICore.EnabledTextSelectability.allowsSelection()", "Bool", "{ EnabledTextSelectability.allowsSelection } as @Sendable () -> Bool", { EnabledTextSelectability.allowsSelection } as @Sendable () -> Bool, импорт: "SwiftUI")
        добавить("SwiftUICore.EnabledTextSelectability.enabled()", "EnabledTextSelectability", "{ EnabledTextSelectability.enabled } as @MainActor @Sendable () -> EnabledTextSelectability", { EnabledTextSelectability.enabled } as @MainActor @Sendable () -> EnabledTextSelectability, импорт: "SwiftUI", главныйАктор: true)
        добавить("SwiftUICore.HorizontalAlignment.listRowSeparatorLeading()", "HorizontalAlignment", "{ HorizontalAlignment.listRowSeparatorLeading } as @Sendable () -> HorizontalAlignment", { HorizontalAlignment.listRowSeparatorLeading } as @Sendable () -> HorizontalAlignment, импорт: "SwiftUI")
        добавить("SwiftUICore.HorizontalAlignment.listRowSeparatorTrailing()", "HorizontalAlignment", "{ HorizontalAlignment.listRowSeparatorTrailing } as @Sendable () -> HorizontalAlignment", { HorizontalAlignment.listRowSeparatorTrailing } as @Sendable () -> HorizontalAlignment, импорт: "SwiftUI")
        добавить("SwiftUICore.Material.bar()", "Material", "{ Material.bar } as @Sendable () -> Material", { Material.bar } as @Sendable () -> Material, импорт: "SwiftUI")
    }
}
#endif
