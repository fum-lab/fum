// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import DiskImageKit
import Foundation

@MainActor func примерDiskImageKit(_ числа: inout [String: String]) {
    числа["DiskImageKit.DiskImage.BlockSize.init(rawValue:Int)"] = String(DiskImage.BlockSize.bytes4096.rawValue as Int)
}
