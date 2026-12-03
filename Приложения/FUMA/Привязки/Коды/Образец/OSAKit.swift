// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import OSAKit

@MainActor func примерOSAKit(_ значения: inout [String: String]) {
    значения["OSAKit.OSALanguageFeatures.init(rawValue:UInt)"] = String(OSALanguageFeatures.supportsAECoercion.rawValue as UInt)
    значения["OSAKit.OSAScriptState.init(rawValue:Int)"] = String(OSAScriptState.recording.rawValue as Int)
    значения["OSAKit.OSAStorageOptions.init(rawValue:UInt)"] = String(OSAStorageOptions.compileIntoContext.rawValue as UInt)
}
