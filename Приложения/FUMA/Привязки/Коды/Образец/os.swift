// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import os

@MainActor func примерos(_ числа: inout [String: String]) {
    числа["os.OSAllocatedUnfairLockFlags.init(rawValue:UInt32)"] = String(OSAllocatedUnfairLockFlags.adaptiveSpin.rawValue as UInt32)
    числа["os.OSLogType.init(rawValue:UInt8)"] = String(OSLogType.debug.rawValue as UInt8)
    числа["os.OSSignpostType.init(rawValue:UInt8)"] = String(OSSignpostType.begin.rawValue as UInt8)
}
