// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import XPC

@MainActor func примерXPC(_ значения: inout [String: String]) {
    значения["XPC.XPCListener.InitializationOptions.init(rawValue:UInt64)"] = String(XPCListener.InitializationOptions.inactive.rawValue as UInt64)
    значения["XPC.XPCSession.InitializationOptions.init(rawValue:UInt64)"] = String(XPCSession.InitializationOptions.inactive.rawValue as UInt64)
}
