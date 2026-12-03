// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ShazamKit

@MainActor func примерShazamKit(_ числа: inout [String: String]) {
    числа["ShazamKit.SHError.Code.init(rawValue:Int)"] = String(SHError.Code.audioDiscontinuity.rawValue as Int)
}
