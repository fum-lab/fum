// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import FileProviderUI
import Foundation

@MainActor func примерFileProviderUI(_ значения: inout [String: String]) {
    значения["FileProviderUI.FPUIActionIdentifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in FPUIActionIdentifier(rawValue: n).rawValue }
    значения["FileProviderUI.FPUIExtensionErrorCode.init(rawValue:UInt)"] = String(FPUIExtensionErrorCode.failed.rawValue as UInt)
}
