// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SystemExtensions

@MainActor func примерSystemExtensions(_ числа: inout [String: String]) {
    числа["SystemExtensions.OSSystemExtensionError.Code.init(rawValue:Int)"] = String(OSSystemExtensionError.Code.authorizationRequired.rawValue as Int)
    числа["SystemExtensions.OSSystemExtensionRequest.ReplacementAction.init(rawValue:Int)"] = String(OSSystemExtensionRequest.ReplacementAction.cancel.rawValue as Int)
    числа["SystemExtensions.OSSystemExtensionRequest.Result.init(rawValue:Int)"] = String(OSSystemExtensionRequest.Result.completed.rawValue as Int)
}
