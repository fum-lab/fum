// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import OpenCL

@MainActor func примерOpenCL(_ числа: inout [String: String]) {
    числа["OpenCL.clk_sampler_type.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in clk_sampler_type(rawValue: n).rawValue }
}
