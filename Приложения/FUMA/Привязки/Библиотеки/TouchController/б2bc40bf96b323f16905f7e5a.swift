// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalKit
import TouchController

extension КаталогAPI {
    mutating func б2bc40bf96b323f16905f7e5a() {
        часть0()
    }

    private mutating func часть0() {
        добавить("TouchController.TCTouchControllerDescriptor.init(mtkView:MetalKit.MTKView)", "TCTouchControllerDescriptor", "{ TCTouchControllerDescriptor(mtkView: $0) } as @MainActor @Sendable (MetalKit.MTKView) -> TCTouchControllerDescriptor", { TCTouchControllerDescriptor(mtkView: $0) } as @MainActor @Sendable (MetalKit.MTKView) -> TCTouchControllerDescriptor, зависимости: ["MetalKit"], главныйАктор: true)
    }
}
