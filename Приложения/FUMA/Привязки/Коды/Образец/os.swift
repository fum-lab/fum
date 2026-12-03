// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import os

@MainActor func примерos(_ значения: inout [String: String]) {
    значения["os.OSAllocatedUnfairLockFlags.init(rawValue:UInt32)"] = String(OSAllocatedUnfairLockFlags.adaptiveSpin.rawValue as UInt32)
    значения["os.OSLogType.init(rawValue:UInt8)"] = String(OSLogType.debug.rawValue as UInt8)
    значения["os.OSSignpostType.init(rawValue:UInt8)"] = String(OSSignpostType.begin.rawValue as UInt8)
}
