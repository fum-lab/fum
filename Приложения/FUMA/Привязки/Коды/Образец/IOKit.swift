// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import IOKit

@MainActor func примерIOKit(_ числа: inout [String: String]) {
    числа["IOKit.IOURLError.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in IOURLError(rawValue: n).rawValue }
}
