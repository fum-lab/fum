// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import OSAKit

@MainActor func примерOSAKit(_ числа: inout [String: String]) {
    числа["OSAKit.OSALanguageFeatures.init(rawValue:UInt)"] = String(OSALanguageFeatures.supportsAECoercion.rawValue as UInt)
    числа["OSAKit.OSAScriptState.init(rawValue:Int)"] = String(OSAScriptState.recording.rawValue as Int)
    числа["OSAKit.OSAStorageOptions.init(rawValue:UInt)"] = String(OSAStorageOptions.compileIntoContext.rawValue as UInt)
}
