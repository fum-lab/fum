// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import IOSurface

extension КаталогAPI {
    mutating func б14f95a3ac31f6270e929f720() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreImage.CIRenderDestination.init(ioSurface:IOSurface.IOSurface)", "CIRenderDestination", "{ CIRenderDestination(ioSurface: $0) } as @MainActor @Sendable (IOSurface) -> CIRenderDestination", { CIRenderDestination(ioSurface: $0) } as @MainActor @Sendable (IOSurface) -> CIRenderDestination, зависимости: ["IOSurface"], главныйАктор: true)
    }
}
