// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import XPC

@MainActor func примерXPC(_ числа: inout [String: String]) {
    числа["XPC.XPCListener.InitializationOptions.init(rawValue:UInt64)"] = String(XPCListener.InitializationOptions.inactive.rawValue as UInt64)
    числа["XPC.XPCSession.InitializationOptions.init(rawValue:UInt64)"] = String(XPCSession.InitializationOptions.inactive.rawValue as UInt64)
}
