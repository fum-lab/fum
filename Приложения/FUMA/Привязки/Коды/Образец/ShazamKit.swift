// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ShazamKit

@MainActor func примерShazamKit(_ значения: inout [String: String]) {
    значения["ShazamKit.SHError.Code.init(rawValue:Int)"] = String(SHError.Code.audioDiscontinuity.rawValue as Int)
    значения["ShazamKit.SHMediaItemProperty.init(rawValue:String)"] = String(SHMediaItemProperty.ISRC.rawValue as String)
}
