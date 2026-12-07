// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ColorSync
import Foundation
import class ColorSync.ColorSyncProfile

@MainActor func примерColorSync(_ значения: inout [String: String]) {
    значения["ColorSync.ColorSyncAlphaInfo.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ColorSyncAlphaInfo(rawValue: n).rawValue }
    значения["ColorSync.ColorSyncDataDepth.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ColorSyncDataDepth(rawValue: n).rawValue }
}
