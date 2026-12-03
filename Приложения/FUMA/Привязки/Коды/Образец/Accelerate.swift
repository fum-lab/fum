// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Accelerate
import Foundation

@MainActor func примерAccelerate(_ числа: inout [String: String]) {
    числа["Accelerate.vDSP_DCT_Type.init(rawValue:Int32)"] = String(vDSP_DCT_Type.II.rawValue as Int32)
    числа["Accelerate.vDSP_DFT_Direction.init(rawValue:Int32)"] = String(vDSP_DFT_Direction.FORWARD.rawValue as Int32)
}
