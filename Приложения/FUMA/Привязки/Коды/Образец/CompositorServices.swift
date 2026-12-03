// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CompositorServices
import Foundation

@MainActor func примерCompositorServices(_ числа: inout [String: String]) {
    числа["CompositorServices.AxisDirectionConvention.init(rawValue:UInt8)"] = String(AxisDirectionConvention.rightDownBack.rawValue as UInt8)
    числа["CompositorServices.LayerRenderer.Drawable.State.init(rawValue:UInt32)"] = String(LayerRenderer.Drawable.State.available.rawValue as UInt32)
    числа["CompositorServices.LayerRenderer.Drawable.Target.init(rawValue:UInt32)"] = String(LayerRenderer.Drawable.Target.builtIn.rawValue as UInt32)
    числа["CompositorServices.LayerRenderer.Drawable.TrackingArea.Identifier.init(rawValue:UInt64)"] = String(LayerRenderer.Drawable.TrackingArea.Identifier.invalid.rawValue as UInt64)
    числа["CompositorServices.LayerRenderer.Drawable.TrackingArea.RenderValue.init(rawValue:UInt16)"] = String(LayerRenderer.Drawable.TrackingArea.RenderValue.invalid.rawValue as UInt16)
    числа["CompositorServices.LayerRenderer.Layout.init(rawValue:UInt32)"] = String(LayerRenderer.Layout.dedicated.rawValue as UInt32)
    числа["CompositorServices.LayerRenderer.State.init(rawValue:UInt32)"] = String(LayerRenderer.State.invalidated.rawValue as UInt32)
}
