// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuickLook

extension КаталогAPI {
    mutating func бb4a943ca8179aeeefb4f05f2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuickLook.QLPreviewSceneActivationConfiguration.Options.initialPreviewIndex(QLPreviewSceneActivationConfiguration.Options)", "Int", "{ $0.initialPreviewIndex } as @MainActor @Sendable (QLPreviewSceneActivationConfiguration.Options) -> Int", { $0.initialPreviewIndex } as @MainActor @Sendable (QLPreviewSceneActivationConfiguration.Options) -> Int, главныйАктор: true)
        добавитьИзменение("QuickLook.QLPreviewSceneActivationConfiguration.Options.initialPreviewIndex(QLPreviewSceneActivationConfiguration.Options,Int) set", "Void", "{ $0.initialPreviewIndex = $1 } as @MainActor @Sendable (inout QLPreviewSceneActivationConfiguration.Options, Int) -> Void", { $0.initialPreviewIndex = $1 } as @MainActor @Sendable (inout QLPreviewSceneActivationConfiguration.Options, Int) -> Void, главныйАктор: true)
        добавить("QuickLook.QLPreviewSceneActivationConfiguration.init(itemsAt:[Foundation.URL],options:QLPreviewSceneActivationConfiguration.Options?)", "QLPreviewSceneActivationConfiguration", "{ QLPreviewSceneActivationConfiguration(itemsAt: $0, options: $1) } as @MainActor @Sendable ([Foundation.URL], QLPreviewSceneActivationConfiguration.Options?) -> QLPreviewSceneActivationConfiguration", { QLPreviewSceneActivationConfiguration(itemsAt: $0, options: $1) } as @MainActor @Sendable ([Foundation.URL], QLPreviewSceneActivationConfiguration.Options?) -> QLPreviewSceneActivationConfiguration, главныйАктор: true)
    }
}
