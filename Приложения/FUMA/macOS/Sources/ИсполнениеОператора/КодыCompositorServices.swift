// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CompositorServices
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCompositorServices() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CompositorServices.AxisDirectionConvention.rawValue(AxisDirectionConvention)", "UInt8", "{ $0.rawValue } as @Sendable (AxisDirectionConvention) -> UInt8", { $0.rawValue } as @Sendable (AxisDirectionConvention) -> UInt8)
        добавить("CompositorServices.LayerRenderer.Drawable.State.rawValue(LayerRenderer.Drawable.State)", "UInt32", "{ $0.rawValue } as @Sendable (LayerRenderer.Drawable.State) -> UInt32", { $0.rawValue } as @Sendable (LayerRenderer.Drawable.State) -> UInt32)
        добавить("CompositorServices.LayerRenderer.Drawable.Target.rawValue(LayerRenderer.Drawable.Target)", "UInt32", "{ $0.rawValue } as @Sendable (LayerRenderer.Drawable.Target) -> UInt32", { $0.rawValue } as @Sendable (LayerRenderer.Drawable.Target) -> UInt32)
        добавить("CompositorServices.LayerRenderer.Drawable.TrackingArea.Identifier.rawValue(LayerRenderer.Drawable.TrackingArea.Identifier)", "UInt64", "{ $0.rawValue } as @Sendable (LayerRenderer.Drawable.TrackingArea.Identifier) -> UInt64", { $0.rawValue } as @Sendable (LayerRenderer.Drawable.TrackingArea.Identifier) -> UInt64)
        добавить("CompositorServices.LayerRenderer.Drawable.TrackingArea.RenderValue.rawValue(LayerRenderer.Drawable.TrackingArea.RenderValue)", "UInt16", "{ $0.rawValue } as @Sendable (LayerRenderer.Drawable.TrackingArea.RenderValue) -> UInt16", { $0.rawValue } as @Sendable (LayerRenderer.Drawable.TrackingArea.RenderValue) -> UInt16)
        добавить("CompositorServices.LayerRenderer.Layout.rawValue(LayerRenderer.Layout)", "UInt32", "{ $0.rawValue } as @Sendable (LayerRenderer.Layout) -> UInt32", { $0.rawValue } as @Sendable (LayerRenderer.Layout) -> UInt32)
        добавить("CompositorServices.LayerRenderer.State.rawValue(LayerRenderer.State)", "UInt32", "{ $0.rawValue } as @Sendable (LayerRenderer.State) -> UInt32", { $0.rawValue } as @Sendable (LayerRenderer.State) -> UInt32)
    }
}
#endif
