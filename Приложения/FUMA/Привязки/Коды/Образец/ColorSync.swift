// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ColorSync
import Foundation

@MainActor func примерColorSync(_ числа: inout [String: String]) {
    числа["ColorSync.ColorSyncAlphaInfo.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ColorSyncAlphaInfo(rawValue: n).rawValue }
    числа["ColorSync.ColorSyncDataDepth.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ColorSyncDataDepth(rawValue: n).rawValue }
}
