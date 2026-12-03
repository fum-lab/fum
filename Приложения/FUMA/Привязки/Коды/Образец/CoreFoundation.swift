// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import Foundation

@MainActor func примерCoreFoundation(_ числа: inout [String: String]) {
    числа["CoreFoundation.CFRunLoopRunResult.init(rawValue:Int32)"] = String(CFRunLoopRunResult.finished.rawValue as Int32)
    числа["CoreFoundation.CGRectEdge.init(rawValue:UInt32)"] = String(CGRectEdge.maxXEdge.rawValue as UInt32)
}
