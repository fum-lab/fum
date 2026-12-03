// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CompositorServices
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б582463c820be694825d1f377_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CompositorServices.LayerRenderer.Configuration.supportsMTL4(LayerRenderer.Configuration)", "Bool", "{ $0.supportsMTL4 } as @MainActor @Sendable (LayerRenderer.Configuration) -> Bool", { $0.supportsMTL4 } as @MainActor @Sendable (LayerRenderer.Configuration) -> Bool, главныйАктор: true)
        добавитьИзменение("CompositorServices.LayerRenderer.Configuration.supportsMTL4(LayerRenderer.Configuration,Bool) set", "Void", "{ $0.supportsMTL4 = $1 } as @MainActor @Sendable (inout LayerRenderer.Configuration, Bool) -> Void", { $0.supportsMTL4 = $1 } as @MainActor @Sendable (inout LayerRenderer.Configuration, Bool) -> Void, главныйАктор: true)
        добавить("CompositorServices.LayerRenderer.Drawable.addRenderContext(LayerRenderer.Drawable)", "LayerRenderer.Drawable.RenderContext", "{ $0.addRenderContext() } as @MainActor @Sendable (LayerRenderer.Drawable) -> LayerRenderer.Drawable.RenderContext", { $0.addRenderContext() } as @MainActor @Sendable (LayerRenderer.Drawable) -> LayerRenderer.Drawable.RenderContext, главныйАктор: true)
        добавить("CompositorServices.LayerRenderer.Drawable.encodePresent(LayerRenderer.Drawable)", "Void", "{ $0.encodePresent() } as @MainActor @Sendable (LayerRenderer.Drawable) -> Void", { $0.encodePresent() } as @MainActor @Sendable (LayerRenderer.Drawable) -> Void, главныйАктор: true)
    }
}
#endif
