// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SafariServices

@MainActor func примерSafariServices(_ числа: inout [String: String]) {
    числа["SafariServices.SFErrorCode.init(rawValue:Int)"] = String(SFErrorCode.loadingInterrupted.rawValue as Int)
    числа["SafariServices.SFSafariServicesVersion.init(rawValue:Int)"] = String(SFSafariServicesVersion.version10_0.rawValue as Int)
    числа["SafariServices.SFSafariSettingsError.init(rawValue:Int)"] = String(SFSafariSettingsError.failed.rawValue as Int)
}
