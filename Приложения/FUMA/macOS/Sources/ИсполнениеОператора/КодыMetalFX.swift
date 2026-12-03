// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalFX

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMetalFX() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MetalFX.MTLFXSpatialScalerColorProcessingMode.rawValue(MTLFXSpatialScalerColorProcessingMode)", "Int", "{ $0.rawValue } as @Sendable (MTLFXSpatialScalerColorProcessingMode) -> Int", { $0.rawValue } as @Sendable (MTLFXSpatialScalerColorProcessingMode) -> Int)
    }
}
#endif
