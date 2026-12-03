// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AppTrackingTransparency
import Foundation

@MainActor func примерAppTrackingTransparency(_ числа: inout [String: String]) {
    числа["AppTrackingTransparency.ATTrackingManager.AuthorizationStatus.init(rawValue:UInt)"] = String(ATTrackingManager.AuthorizationStatus.authorized.rawValue as UInt)
}
