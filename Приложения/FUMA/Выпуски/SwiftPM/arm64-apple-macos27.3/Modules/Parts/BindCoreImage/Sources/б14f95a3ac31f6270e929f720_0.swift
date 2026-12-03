// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import IOSurface

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б14f95a3ac31f6270e929f720_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreImage.CIRenderDestination.init(ioSurface:IOSurface.IOSurface)", "CIRenderDestination", "{ CIRenderDestination(ioSurface: $0) } as @MainActor @Sendable (IOSurface) -> CIRenderDestination", { CIRenderDestination(ioSurface: $0) } as @MainActor @Sendable (IOSurface) -> CIRenderDestination, зависимости: ["IOSurface"], главныйАктор: true)
    }
}
#endif
