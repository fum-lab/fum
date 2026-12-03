// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Accelerate
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAccelerate() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Accelerate.vDSP_DCT_Type.rawValue(vDSP_DCT_Type)", "Int32", "{ $0.rawValue } as @Sendable (vDSP_DCT_Type) -> Int32", { $0.rawValue } as @Sendable (vDSP_DCT_Type) -> Int32)
        добавить("Accelerate.vDSP_DFT_Direction.rawValue(vDSP_DFT_Direction)", "Int32", "{ $0.rawValue } as @Sendable (vDSP_DFT_Direction) -> Int32", { $0.rawValue } as @Sendable (vDSP_DFT_Direction) -> Int32)
    }
}
#endif
