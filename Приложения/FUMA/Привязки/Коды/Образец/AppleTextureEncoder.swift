// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AppleTextureEncoder
import Foundation

@MainActor func примерAppleTextureEncoder(_ значения: inout [String: String]) {
    значения["AppleTextureEncoder.at_alpha_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in at_alpha_t(rawValue: n).rawValue }
    значения["AppleTextureEncoder.at_block_format_t.init(rawValue:UInt)"] = подобрать { (n: UInt) -> UInt? in at_block_format_t(rawValue: n).rawValue }
    значения["AppleTextureEncoder.at_error_t.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in at_error_t(rawValue: n).rawValue }
    значения["AppleTextureEncoder.at_flags_t.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in at_flags_t(rawValue: n).rawValue }
    значения["AppleTextureEncoder.at_texel_format_t.init(rawValue:UInt)"] = подобрать { (n: UInt) -> UInt? in at_texel_format_t(rawValue: n).rawValue }
}
