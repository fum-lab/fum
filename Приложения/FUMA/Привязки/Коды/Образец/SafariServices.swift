// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SafariServices

@MainActor func примерSafariServices(_ значения: inout [String: String]) {
    значения["SafariServices.SFErrorCode.init(rawValue:Int)"] = String(SFErrorCode.loadingInterrupted.rawValue as Int)
    значения["SafariServices.SFSafariServicesVersion.init(rawValue:Int)"] = String(SFSafariServicesVersion.version10_0.rawValue as Int)
    значения["SafariServices.SFSafariSettingsError.init(rawValue:Int)"] = String(SFSafariSettingsError.failed.rawValue as Int)
}
