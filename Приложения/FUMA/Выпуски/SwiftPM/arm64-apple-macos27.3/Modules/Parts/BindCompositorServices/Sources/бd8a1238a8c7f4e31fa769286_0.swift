// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import ARKit
import CompositorServices
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd8a1238a8c7f4e31fa769286_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CompositorServices.LayerRenderer.Drawable.deviceAnchor(LayerRenderer.Drawable)", "ARKit.DeviceAnchor?", "{ $0.deviceAnchor } as @MainActor @Sendable (LayerRenderer.Drawable) -> ARKit.DeviceAnchor?", { $0.deviceAnchor } as @MainActor @Sendable (LayerRenderer.Drawable) -> ARKit.DeviceAnchor?, зависимости: ["ARKit"], главныйАктор: true)
    }
}
#endif
