// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SecurityInterface

@MainActor func примерSecurityInterface(_ числа: inout [String: String]) {
    числа["SecurityInterface.SFAuthorizationViewState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in SFAuthorizationViewState(rawValue: n).rawValue }
    числа["SecurityInterface.SFButtonType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in SFButtonType(rawValue: n).rawValue }
    числа["SecurityInterface.SFViewType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in SFViewType(rawValue: n).rawValue }
}
